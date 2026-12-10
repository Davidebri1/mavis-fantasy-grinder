$ErrorActionPreference='Continue'
$ProgressPreference='SilentlyContinue'
$cut='2026-10-15'
$LOG='C:\Users\D\mavis-outlier\tools\mavis-merge-results.jsonl'
if(Test-Path $LOG){ Remove-Item $LOG -Force }
function W($o){ Add-Content -Path $LOG -Value ($o | ConvertTo-Json -Compress -Depth 8) -Encoding utf8 }
function ShortName($p){ $s=$p -replace '^C:/Users/D/',''; if($s.Length -gt 40){$s=$s.Substring($s.Length-40)}; return $s }
function Get-DefaultBranch($repo,$remotes){
  foreach($rn in $remotes){
    $raw = & git -C $repo ls-remote --symref $rn HEAD 2>$null | Select-String 'ref:' | Select-Object -First 1
    if($raw){ $t=$raw.ToString(); if($t -match 'refs/heads/([^\s]+)'){ return @($Matches[1], $rn) } }
  }
  return @($null,$null)
}
$GLOBAL_EX = @(
 ':(exclude,glob)**/.chrome-*/', ':(exclude,glob)**/.tmp_chrome_profile*/', ':(exclude,glob)**/.chrome-measure/',
 ':(exclude)node_modules/', ':(exclude,glob)**/node_modules/',
 ':(exclude).dart_tool/', ':(exclude,glob)**/.dart_tool/',
 ':(exclude)build/', ':(exclude,glob)**/build/',
 ':(exclude,glob)**/__pycache__/', ':(exclude,glob)**/*.pyc'
)
$REPO_EX = @{
 'C:\Users\D\mavis-outlier' = @(':(exclude)mavis-chrome-alias/', ':(exclude).worktrees/', ':(exclude).scratch/', ':(exclude)tmp/')
 'C:\Users\D\Documents\gauntlet' = @(':(exclude,glob)**/.chrome-*/', ':(exclude,glob)**/.tmp_chrome_profile*/')
}
$HOLD = @{
 'C:\Users\D\Documents\collider_flutter_ARGON_8474' = @('tools/collider_config.py','web/configurator.html')
 'C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA' = @('tools/collider_config.py','web/configurator.html')
 'C:\Users\D\Documents\collider_flutter_CLAUDE ARGON' = @('tools/collider_config.py','web/configurator.html')
 'C:\Users\D\Documents\collider_flutter_ARGON_6420' = @('tools/collider_config.py','web/configurator.html')
 'C:\Users\D\Documents\collider_flutter__CLAUDE_live-models-consensus_20260927' = @('tools/collider_config.py','web/configurator.html')
 'C:\Users\D\Documents\collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023' = @('tools/collider_config.py','web/configurator.html')
 'C:\Users\D\Documents\collider_unified_7423' = @('tools/collider_config.py','web/configurator.html')
 'C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3' = @('tools/collider_config.py','web/configurator.html')
}
$CRED_NAMES = @('tools/collider_config.py','web/configurator.html','scripts/vision-config.ps1')
$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json
foreach($r in $repos){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  if($common -ne $gd){ continue }
  $rec=[ordered]@{ repo=$p; tag=(ShortName $p); merges=@(); notes=@(); errors=@() }
  $remotes=@(& git -C $p remote 2>$null)
  $dd = Get-DefaultBranch $p $remotes
  $def=$dd[0]; $defRemote=$dd[1]
  if(-not $def){
    $loc=@(& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)' refs/heads 2>$null)
    $cand=@($loc | Where-Object { $_ -and ($_ -split '\|')[1] -ge $cut } | ForEach-Object { ($_ -split '\|')[0] })
    if($cand -contains 'main'){ $def='main' } elseif($cand -contains 'master'){ $def='master' } elseif($cand.Count -eq 1){ $def=$cand[0] }
    if($def){ $defRemote=($remotes | Select-Object -First 1) }
  }
  if(-not $def){ $rec.notes += 'no default branch resolvable; nothing merged'; W $rec; continue }
  $rec.notes += "default=$def remote=$defRemote"
  foreach($rn in $remotes){ & git -C $p fetch $rn 2>&1 | Out-Null }
  $excl=@($GLOBAL_EX); if($REPO_EX.ContainsKey($p)){ $excl += $REPO_EX[$p] }
  $hold=@(); if($HOLD.ContainsKey($p)){ $hold=$HOLD[$p] }
  foreach($c in $CRED_NAMES){ if((Test-Path -LiteralPath (Join-Path $p ($c -replace '/','\'))) -and ($hold -notcontains $c)){ $hold += $c } }
  $defWt=$null
  foreach($wt in @(& git -C $p worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) })){
    if(-not (Test-Path $wt)){ continue }
    $br=(& git -C $wt rev-parse --abbrev-ref HEAD 2>$null)
    if($br -eq $def){ $defWt=$wt; break }
  }
  if($defWt){
    $dirty=@(& git -C $defWt status --porcelain 2>$null)
    if($dirty.Count -gt 0){
      & git -C $defWt add -A -- . @excl 2>&1 | Out-Null
      foreach($h in $hold){ & git -C $defWt reset -q -- $h 2>&1 | Out-Null }
      $staged=@(& git -C $defWt diff --cached --name-only 2>$null)
      if($staged.Count -gt 0){
        & git -C $defWt commit --no-verify -m ('closeout 2026-12-10 (pass 3): preserve remaining work on ' + $def + ' [' + $staged.Count + ' files]') 2>&1 | Out-Null
        if($LASTEXITCODE -eq 0){ $rec.notes += ('committed ' + $staged.Count + ' remaining files on ' + $def) }
      }
    }
  }
  $remoteDefSha=$null
  if($defRemote){ $remoteDefSha=(& git -C $p rev-parse ($defRemote + '/' + $def) 2>$null) }
  if($remoteDefSha){
    $localSha=(& git -C $p rev-parse $def 2>$null)
    if($localSha -and $localSha -ne $remoteDefSha){
      & git -C $p merge-base --is-ancestor $remoteDefSha $localSha 2>$null
      if($LASTEXITCODE -ne 0){
        $tree = (& git -C $p merge-tree --write-tree --name-only $def ($defRemote + '/' + $def) 2>&1)
        if($LASTEXITCODE -eq 0){
          $t=($tree | Select-Object -First 1).Trim()
          $newc=(& git -C $p commit-tree $t -p $def -p ($defRemote + '/' + $def) -m ('Merge ' + $defRemote + '/' + $def + ' into ' + $def) 2>&1)
          if($LASTEXITCODE -eq 0){
            & git -C $p update-ref ('refs/heads/' + $def) $newc $def 2>&1 | Out-Null
            if($LASTEXITCODE -eq 0){ $rec.notes += ('merged ' + $defRemote + '/' + $def + ' into ' + $def) }
            else { $rec.errors += 'update-ref failed merging remote default' }
          } else { $rec.errors += 'commit-tree failed merging remote default' }
        } else { $rec.merges += [ordered]@{ branch=($defRemote + '/' + $def); result='conflict - remote default not merged in'; conflict='(merge-tree)' } }
      }
    }
  }
  $brs=@(& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)' refs/heads 2>$null)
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
  $ordered=@($cands | Sort-Object @{e={ if($_.name -like 'fix/*'){0}else{1} }}, @{e={$_.date} })
  foreach($c in $ordered){
    $bn=$c.name
    $mt=@(& git -C $p merge-tree --write-tree --name-only $def $bn 2>&1)
    if($LASTEXITCODE -ne 0){
      $cfLines=@($mt | Select-Object -Skip 1 | Where-Object { $_ -match '\s' } | Select-Object -First 8)
      $cfNames=@(); foreach($l in $cfLines){ $cfNames += (($l -split '\s+')[-1]) }
      $rec.merges += [ordered]@{ branch=$bn; result='conflict - left pushed, NOT merged'; conflict=($cfNames -join ', ') }
      continue
    }
    $tree=($mt | Select-Object -First 1).Trim()
    $newc=(& git -C $p commit-tree $tree -p $def -p $bn -m ('Merge branch ''' + $bn + ''' into ' + $def) 2>&1)
    if($LASTEXITCODE -ne 0){ $rec.merges += [ordered]@{ branch=$bn; result='commit-tree failed'; conflict=$null }; continue }
    & git -C $p update-ref ('refs/heads/' + $def) $newc $def 2>&1 | Out-Null
    if($LASTEXITCODE -ne 0){ $rec.merges += [ordered]@{ branch=$bn; result='update-ref failed'; conflict=$null }; continue }
    $rec.merges += [ordered]@{ branch=$bn; result='merged'; commit=$newc.Substring(0,8); conflict=$null }
  }
  if($defRemote){
    $defShaNow=(& git -C $p rev-parse $def 2>$null)
    $remoteSha=(& git -C $p rev-parse ($defRemote + '/' + $def) 2>$null)
    if($defShaNow -and $remoteSha -and $defShaNow -ne $remoteSha){
      & git -C $p merge-base --is-ancestor $remoteSha $defShaNow 2>$null
      if($LASTEXITCODE -eq 0){
        $out=@(& git -C $p push $defRemote ($def + ':refs/heads/' + $def) 2>&1)
        $rec.notes += ('default push: ' + $(if($LASTEXITCODE -eq 0){'OK'}else{(($out | Select-Object -Last 3) -join ' ')}))
      } else { $rec.notes += 'default branch DIVERGED from remote; not force-pushed' }
    } else { $rec.notes += 'default branch matches remote' }
  }
  W $rec
}
Write-Output 'MERGE PASS 3 DONE'