$ErrorActionPreference='Continue'
$ProgressPreference='SilentlyContinue'
$cut='2026-10-15'
$ID_NAME='Davidebri1'
$ID_MAIL='Davidebri1@users.noreply.github.com'
$LOG='C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl'
if(Test-Path $LOG){ Remove-Item $LOG -Force }

# ---- per-repo exclusions: paths never committed (secrets / machine-local scratch) ----
$EXCLUDE = @{
  'C:\Users\D\mavis-outlier' = @('mavis-chrome-alias/','/.worktrees/','/.scratch/','/tmp/')
  'C:\Users\D\Documents\collider_flutter_ARGON_8474' = @('tools/collider_config.py','web/configurator.html')
}

function W($o){ $line = ($o | ConvertTo-Json -Compress -Depth 6); Add-Content -Path $LOG -Value $line -Encoding utf8 }

$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json

foreach($r in $repos){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  if($common -ne $gd){ continue }   # linked worktree: handled with its parent repo
  $rec=[ordered]@{ repo=$p; commits=@(); pushes=@(); merges=@(); notes=@() }

  # ---------- identity ----------
  if(-not (& git -C $p config user.email)){ & git -C $p config user.name $ID_NAME | Out-Null; & git -C $p config user.email $ID_MAIL | Out-Null; $rec.notes += 'set repo-local identity (was missing)' }

  # ---------- remotes / default branch ----------
  $remotes=@(& git -C $p remote 2>$null)
  $def=$null; $defRemote=$null
  foreach($rn in $remotes){
    $sym=(& git -C $p ls-remote --symref $rn HEAD 2>$null | Select-String 'ref:' | ForEach-Object { ($_ -split 'refs/heads/')[1] } | Select-Object -First 1)
    if($sym){ $def=$sym.Trim(); $defRemote=$rn; break }
  }
  if(-not $def){
    $loc=@(& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)' refs/heads 2>$null)
    $cand=$loc | Where-Object { ($_ -split '\|')[1] -ge $cut } | ForEach-Object { ($_ -split '\|')[0] }
    if($cand -contains 'main'){ $def='main' } elseif($cand -contains 'master'){ $def='master' } elseif($cand.Count -eq 1){ $def=$cand[0] }
    if($def){ $defRemote=($remotes | Select-Object -First 1) }
  }
  if(-not $def){ $rec.notes += 'no default branch determinable; skipping merges'; W $rec; continue }

  # ---------- 1. COMMIT in every worktree ----------
  $excl = @(); if($EXCLUDE.ContainsKey($p)){ $excl=$EXCLUDE[$p] }
  foreach($wt in (& git -C $p worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) })){
    if(-not (Test-Path $wt)){ continue }
    $st=@(& git -C $wt status --porcelain 2>$null)
    if($st.Count -eq 0){ continue }
    $br=(& git -C $wt rev-parse --abbrev-ref HEAD 2>$null)
    $detached = ($br -eq 'HEAD')
    $short=$wt.Replace('C:\Users\D\','')
    if($short.Length -gt 45){ $short=$short.Substring($short.Length-45) }
    if($detached){
      $nb='closeout/20261210-'+($short -replace '[^A-Za-z0-9]+','-').Trim('-')
      if($nb.Length -gt 60){ $nb=$nb.Substring(0,60) }
      & git -C $wt switch -c $nb 2>&1 | Out-Null
      $br=$nb
      $rec.notes += ("detached worktree $wt -> new branch $br")
    }
    # stage all except exclusions
    & git -C $wt add -A -- . 2>&1 | Out-Null
    foreach($x in $excl){
      $rel=$x.TrimStart('/')
      & git -C $wt reset -q -- $rel 2>&1 | Out-Null
      $still=@(& git -C $wt status --porcelain -- $rel 2>$null)
      if($still){ $rec.notes += ("HELD BACK: $rel") }
    }
    $staged=@(& git -C $wt diff --cached --name-only 2>$null)
    if($staged.Count -eq 0){ $rec.notes += ("no staged changes in $wt (all excluded)"); continue }
    $msg="closeout 2026-12-10: commit outstanding work in $short ($($staged.Count) files)"
    $out=& git -C $wt commit -m $msg 2>&1
    if($LASTEXITCODE -eq 0){
      $sha=(& git -C $wt rev-parse --short HEAD 2>$null)
      $rec.commits += [ordered]@{ worktree=$wt; branch=$br; sha=$sha; files=$staged.Count; message=$msg }
    } else { $rec.notes += ("COMMIT FAILED in $wt : " + (($out | Select-Object -Last 2) -join ' ')) }
  }

  # ---------- 2. PUSH every branch that has a remote ----------
  $branches=@(& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)|%(upstream:short)|%(upstream:remotename)' refs/heads 2>$null)
  $defaultSha=(& git -C $p rev-parse $def 2>$null)
  foreach($b in $branches){
    if(-not $b){continue}
    $x=$b -split '\|'; $bn=$x[0]; $up=$x[2]; $upr=$x[3]
    if($bn -eq $def){ continue }
    $inWin = ($x[1] -ge $cut)
    $hasUp = [bool]$up
    $target=$null; $remote=$null
    if($hasUp){ $target=$up; $remote=$upr }
    else {
      # branch with no upstream: push it to the default remote when it carries commits the default branch lacks (otherwise the work is already in the default branch)
      $sha=(& git -C $p rev-parse $bn 2>$null)
      $contained=$false
      if($defaultSha){ & git -C $p merge-base --is-ancestor $sha $defaultSha 2>$null; if($LASTEXITCODE -eq 0){$contained=$true} }
      if(-not $contained -and $defRemote){ $remote=$defRemote; $target="refs/heads/$bn" }
    }
    if(-not $remote){ continue }
    $out=& git -C $p push $remote "${bn}:refs/heads/${bn}" 2>&1
    $ok = ($LASTEXITCODE -eq 0)
    $rec.pushes += [ordered]@{ branch=$bn; remote=$remote; target=$target; upstream=$up; ok=$ok; detail=($(if($ok){'up to date'}else{(($out | Select-Object -Last 2) -join ' ')})) }
  }

  # ---------- 3. MERGE into the default branch where clean ----------
  & git -C $p fetch $defRemote 2>&1 | Out-Null
  $inWinBranches=@(& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)' refs/heads 2>$null | Where-Object { $_ -and (($_ -split '\|')[1] -ge $cut) } | ForEach-Object { ($_ -split '\|')[0] } | Where-Object { $_ -ne $def })
  foreach($bn in $inWinBranches){
    $sha=(& git -C $p rev-parse $bn 2>$null); if(-not $sha){continue}
    & git -C $p merge-base --is-ancestor $sha $def 2>$null
    if($LASTEXITCODE -eq 0){ $rec.merges += [ordered]@{ branch=$bn; result='already in default'; conflict=$null }; continue }
    $mt=& git -C $p merge-tree --write-tree --name-only $def $bn 2>&1
    if($LASTEXITCODE -ne 0){
      $cf=@($mt | Select-Object -Skip 1 | Where-Object { $_ -match '\s' } | ForEach-Object { ($_ -split '\s+')[-1] })
      $rec.merges += [ordered]@{ branch=$bn; result='conflict - left pushed'; conflict=($cf -join ', ') }
      continue
    }
    $tree=($mt | Select-Object -First 1).Trim()
    $msg="Merge branch '$bn' into $def"
    $newc=& git -C $p commit-tree $tree -p $def -p $bn -m $msg 2>&1
    if($LASTEXITCODE -ne 0){ $rec.merges += [ordered]@{ branch=$bn; result='commit-tree failed'; conflict=$null }; continue }
    & git -C $p update-ref "refs/heads/$def" $newc $def 2>&1 | Out-Null
    if($LASTEXITCODE -ne 0){ $rec.merges += [ordered]@{ branch=$bn; result='update-ref failed'; conflict=$null }; continue }
    $def=$def; $defaultSha=$newc
    $rec.merges += [ordered]@{ branch=$bn; result='merged (no-ff)'; commit=$newc.Substring(0,8); conflict=$null }
  }

  # ---------- 4. push the updated default branch ----------
  if($rec.merges.Count -gt 0 -and $defRemote){
    $out=& git -C $p push $defRemote "${def}:refs/heads/${def}" 2>&1
    $rec.notes += ('default branch push: ' + $(if($LASTEXITCODE -eq 0){'OK'}else{(($out | Select-Object -Last 2) -join ' ')}))
  }
  W $rec
}
Write-Output 'SWEEP DONE'