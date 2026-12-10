
$ErrorActionPreference='Continue'
$ProgressPreference='SilentlyContinue'
$cut='2026-10-15'
$LOG='C:\Users\D\mavis-outlier\tools\mavis-pushmerge-results.jsonl'
if(Test-Path $LOG){ Remove-Item $LOG -Force }
function W($o){ Add-Content -Path $LOG -Value ($o | ConvertTo-Json -Compress -Depth 8) -Encoding utf8 }
function ShortName($p){ $s=$p -replace '^C:/Users/D/',''; if($s.Length -gt 40){$s=$s.Substring($s.Length-40)}; return $s }

$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json
foreach($r in $repos){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  if($common -ne $gd){ continue }
  $rec=[ordered]@{ repo=$p; tag=(ShortName $p); pushes=@(); merges=@(); notes=@(); errors=@() }

  $remotes=@(& git -C $p remote 2>$null)
  $def=$null; $defRemote=$null
  foreach($rn in $remotes){
    $sym=(& git -C $p ls-remote --symref $rn HEAD 2>$null | Select-String 'ref:' | ForEach-Object { ($_ -split 'refs/heads/')[1] } | Select-Object -First 1)
    if($sym){ $def=$sym.Trim(); $defRemote=$rn; break }
  }
  if(-not $def){
    $loc=@(& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)' refs/heads 2>$null)
    $cand=@($loc | Where-Object { $_ -and ($_ -split '\|')[1] -ge $cut } | ForEach-Object { ($_ -split '\|')[0] })
    if($cand -contains 'main'){ $def='main' } elseif($cand -contains 'master'){ $def='master' } elseif($cand.Count -eq 1){ $def=$cand[0] }
    if($def){ $defRemote=($remotes | Select-Object -First 1) }
  }
  if(-not $def){ $rec.notes += 'no default branch; skipped push/merge'; W $rec; continue }
  $rec.notes += "default=$def remote=$defRemote"

  # fetch (no prune: never remove refs)
  foreach($rn in $remotes){ & git -C $p fetch $rn 2>&1 | Out-Null }

  # ---------- PUSH every branch ----------
  $brs=@(& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)|%(upstream:short)|%(upstream:remotename)' refs/heads 2>$null)
  foreach($b in $brs){
    if(-not $b){continue}
    $x=$b -split '\|'; $bn=$x[0]; $up=$x[2]; $upr=$x[3]
    $targetRemote=$null
    if($up){ $targetRemote=$upr } else {
      # no upstream: push to default remote only when it carries work the default branch lacks
      $sha=(& git -C $p rev-parse $bn 2>$null); if(-not $sha){continue}
      $defSha=(& git -C $p rev-parse $def 2>$null)
      $contained=$false
      if($defSha){ & git -C $p merge-base --is-ancestor $sha $defSha 2>$null; if($LASTEXITCODE -eq 0){$contained=$true} }
      if(-not $contained -and $defRemote){ $targetRemote=$defRemote }
    }
    if(-not $targetRemote){ continue }
    $ok=$false; $detail=''
    for($try=1;$try -le 2;$try++){
      $out=& git -C $p push $targetRemote "${bn}:refs/heads/${bn}" 2>&1
      if($LASTEXITCODE -eq 0){ $ok=$true; $detail='pushed'; break }
      $detail=(($out | Select-Object -Last 2) -join ' ')
      Start-Sleep -Milliseconds 800
    }
    $rec.pushes += [ordered]@{ branch=$bn; remote=$targetRemote; ok=$ok; detail=$detail }
  }

  # ---------- MERGE into default ----------
  # find worktree holding the default branch
  $defWt=$null
  foreach($wt in @(& git -C $p worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) })){
    if(-not (Test-Path $wt)){ continue }
    $br=(& git -C $wt rev-parse --abbrev-ref HEAD 2>$null)
    if($br -eq $def){ $defWt=$wt; break }
  }

  $remoteDefSha = $null
  if($defRemote){ $remoteDefSha=(& git -C $p rev-parse "$defRemote/$def" 2>$null) }

  # bring remote default into local default first (real merge in the worktree)
  if($remoteDefSha -and $defWt){
    $localSha=(& git -C $p rev-parse $def 2>$null)
    if($localSha -and $localSha -ne $remoteDefSha){
      & git -C $p merge-base --is-ancestor $remoteDefSha $localSha 2>$null
      if($LASTEXITCODE -ne 0){
        $out=& git -C $defWt merge --no-ff --no-edit "$defRemote/$def" 2>&1
        if($LASTEXITCODE -eq 0){ $rec.notes += "merged $defRemote/$def into $def" }
        else{
          & git -C $defWt merge --abort 2>&1 | Out-Null
          $rec.merges += [ordered]@{ branch="$defRemote/$def"; result='conflict - remote default not merged'; conflict=(($out | Select-String 'CONFLICT' | Select-Object -First 6) -join ' | ') }
        }
      }
    }
  }

  # candidate branches: in-window, not already in default
  $cands=@()
  foreach($b in $brs){
    if(-not $b){continue}
    $x=$b -split '\|'; $bn=$x[0]; $date=$x[1]
    if($bn -eq $def){ continue }
    if($date -lt $cut){ continue }
    $sha=(& git -C $p rev-parse $bn 2>$null); if(-not $sha){continue}
    & git -C $p merge-base --is-ancestor $sha $def 2>$null
    if($LASTEXITCODE -eq 0){ continue }
    $cands += [ordered]@{ name=$bn; date=$date }
  }
  # priority: fix/* first, then by date ascending
  $ordered=@($cands | Sort-Object @{e={ if($_.name -like 'fix/*'){0}else{1} }}, @{e={$_.date} })

  foreach($c in $ordered){
    $bn=$c.name
    $sha=(& git -C $p rev-parse $bn 2>$null)
    if($defWt){
      $out=& git -C $defWt merge --no-ff --no-edit -m "Merge branch '$bn' into $def" $bn 2>&1
      if($LASTEXITCODE -eq 0){
        $newsha=(& git -C $p rev-parse --short HEAD 2>$null)
        $rec.merges += [ordered]@{ branch=$bn; result='merged'; commit=$newsha; conflict=$null }
      } else {
        & git -C $defWt merge --abort 2>&1 | Out-Null
        $cf=(($out | Select-String 'CONFLICT' | Select-Object -First 8) | ForEach-Object { $_.ToString().Trim() }) -join ' | '
        $rec.merges += [ordered]@{ branch=$bn; result='conflict - left pushed, not merged'; conflict=$cf }
      }
    } else {
      # no worktree on default: use plumbing (no checkout)
      $mt=& git -C $p merge-tree --write-tree --name-only $def $bn 2>&1
      if($LASTEXITCODE -ne 0){
        $cf=(($mt | Select-Object -Skip 1 | Where-Object { $_ -match '\s' } | Select-Object -First 8) | ForEach-Object { ($_ -split '\s+')[-1] }) -join ', '
        $rec.merges += [ordered]@{ branch=$bn; result='conflict - left pushed, not merged'; conflict=$cf }
        continue
      }
      $tree=($mt | Select-Object -First 1).Trim()
      $newc=& git -C $p commit-tree $tree -p $def -p $bn -m "Merge branch '$bn' into $def" 2>&1
      if($LASTEXITCODE -ne 0){ $rec.merges += [ordered]@{ branch=$bn; result='commit-tree failed'; conflict=$null }; continue }
      & git -C $p update-ref "refs/heads/$def" $newc $def 2>&1 | Out-Null
      if($LASTEXITCODE -ne 0){ $rec.merges += [ordered]@{ branch=$bn; result='update-ref failed'; conflict=$null }; continue }
      $rec.merges += [ordered]@{ branch=$bn; result='merged'; commit=$newc.Substring(0,8); conflict=$null }
    }
  }

  # ---------- push updated default ----------
  if($defRemote){
    $defShaNow=(& git -C $p rev-parse $def 2>$null)
    $remoteSha=(& git -C $p rev-parse "$defRemote/$def" 2>$null)
    if($defShaNow -and $defShaNow -ne $remoteSha){
      & git -C $p merge-base --is-ancestor $remoteSha $defShaNow 2>$null
      if($LASTEXITCODE -eq 0){
        $out=& git -C $p push $defRemote "${def}:refs/heads/${def}" 2>&1
        $rec.notes += ('default push: ' + $(if($LASTEXITCODE -eq 0){'OK'}else{(($out | Select-Object -Last 2) -join ' ')}))
      } else {
        $rec.notes += 'default branch diverged from remote; NOT force-pushed'
      }
    } else { $rec.notes += 'default branch already matches remote' }
  }
  W $rec
}
Write-Output 'PUSH+MERGE DONE'
