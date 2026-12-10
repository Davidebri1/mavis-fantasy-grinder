
$ErrorActionPreference='Continue'
$ProgressPreference='SilentlyContinue'
$cut='2026-10-15'
$ID_NAME='Davidebri1'
$ID_MAIL='Davidebri1@users.noreply.github.com'
$LOG='C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl'
$REPORT='C:\Users\D\mavis-outlier\docs\mavis-git-closeout-2026-12-10.md'
if(Test-Path $LOG){ Remove-Item $LOG -Force }

# ---- exclusions: never staged (machine-local scratch / browser profiles / deps) ----
$GLOBAL_EX = @(
 ':(exclude,glob)**/.chrome-*/', ':(exclude,glob)**/.tmp_chrome_profile*/', ':(exclude,glob)**/.chrome-measure/',
 ':(exclude)node_modules/', ':(exclude,glob)**/node_modules/',
 ':(exclude).dart_tool/', ':(exclude,glob)**/.dart_tool/',
 ':(exclude)build/', ':(exclude,glob)**/build/',
 ':(exclude,glob)**/__pycache__/', ':(exclude,glob)**/*.pyc'
)
$REPO_EX = @{
 'C:\Users\D\mavis-outlier' = @(':(exclude)mavis-chrome-alias/', ':(exclude).worktrees/', ':(exclude).scratch/', ':(exclude)tmp/')
 'C:\Users\D\Documents\collider-source-Mimo' = @(':(exclude,glob)**/.chrome-*/', ':(exclude,glob)**/artifacts/qa/.chrome-*/')
 'C:\Users\D\Documents\gauntlet' = @(':(exclude,glob)**/.chrome-*/', ':(exclude,glob)**/.tmp_chrome_profile*/')
}
# ---- credential hold-back: staged out, named in the report ----
$HOLD = @{
 'C:\Users\D\Documents\collider_flutter_ARGON_8474' = @('tools/collider_config.py','web/configurator.html')
 'C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA' = @('tools/collider_config.py','web/configurator.html')
 'C:\Users\D\Documents\collider_flutter_CLAUDE ARGON' = @('tools/collider_config.py','web/configurator.html')
 'C:\Users\D\Documents\collider_flutter_ARGON_6420' = @('tools/collider_config.py','web/configurator.html')
}
$REPO_TAG = @{
 'C:\Users\D\mavis-outlier'='mavis-outlier'
 'C:\Users\D\Documents\collider_flutter_ARGON_8474'='collider_flutter_ARGON_8474'
 'C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA'='collider_flutter_ARGON_8474_CROUTON_ALPHA'
 'C:\Users\D\Documents\collider_flutter_CLAUDE ARGON'='collider_flutter_CLAUDE ARGON'
 'C:\Users\D\Documents\collider_flutter_ARGON_6420'='collider_flutter_ARGON_6420'
 'C:\Users\D\Documents\collider-source-Mimo'='collider-source-Mimo'
 'C:\Users\D\Documents\gauntlet'='gauntlet'
 'C:\Users\D\Documents\gtoons'='gtoons'
}

function W($o){ Add-Content -Path $LOG -Value ($o | ConvertTo-Json -Compress -Depth 8) -Encoding utf8 }
function G($repo,$args){ $o = & git -C $repo @args 2>&1; return $o }
function ShortName($p){ $s = $p -replace '^C:/Users/D/',''; if($s.Length -gt 42){$s=$s.Substring($s.Length-42)}; return $s }

$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json
$idx=0
foreach($r in $repos){
  $idx++
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  if($common -ne $gd){ continue }
  $tag = $REPO_TAG[$p]; if(-not $tag){ $tag = (ShortName $p) -replace '[^A-Za-z0-9]+','-' }
  $rec=[ordered]@{ repo=$p; tag=$tag; commits=@(); pushes=@(); merges=@(); restored=@(); deletedRecorded=@(); held=@(); notes=@(); errors=@() }

  if(-not (& git -C $p config user.email)){ & git -C $p config user.name $ID_NAME | Out-Null; & git -C $p config user.email $ID_MAIL | Out-Null; $rec.notes += 'set repo-local git identity' }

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
  $rec.notes += "default=$def remote=$defRemote remotes=$($remotes -join ',')"
  if(-not $def){ $rec.notes += 'no default branch resolvable; commits+pushes only, no merge'; W $rec; continue }

  $excl=@($GLOBAL_EX); if($REPO_EX.ContainsKey($p)){ $excl += $REPO_EX[$p] }
  $hold=@(); if($HOLD.ContainsKey($p)){ $hold=$HOLD[$p] }

  # ================= COMMIT PHASE (per worktree) =================
  $wts=@(& git -C $p worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) })
  foreach($wt in $wts){
    if(-not (Test-Path $wt)){ continue }
    $st=@(& git -C $wt status --porcelain 2>$null)
    if($st.Count -eq 0){ continue }
    $br=(& git -C $wt rev-parse --abbrev-ref HEAD 2>$null)
    $detached = ($br -eq 'HEAD')
    if($detached){
      $slug=(ShortName $wt) -replace '[^A-Za-z0-9]+','-'
      $slug=$slug.Trim('-'); if($slug.Length -gt 40){$slug=$slug.Substring($slug.Length-40)}
      $nb='closeout/20261210-'+$slug; $n=2
      while(& git -C $wt rev-parse --verify $nb 2>$null){ $nb='closeout/20261210-'+$slug+'-'+$n; $n++ }
      & git -C $wt switch -c $nb 2>&1 | Out-Null
      if($LASTEXITCODE -ne 0){ $rec.errors += "could not create branch $nb in $wt" ; continue }
      $br=$nb
      $rec.notes += "detached worktree $(ShortName $wt) -> branch $nb"
    }
    # --- deletion policy: restore files still referenced by tracked content ---
    $del=@(& git -C $wt diff --name-only --diff-filter=D 2>$null)
    $deletedStaged=@(& git -C $wt diff --cached --name-only --diff-filter=D 2>$null)
    $delAll=@($del + $deletedStaged | Select-Object -Unique)
    if($delAll.Count -gt 0){
      $referenced=@{}
      $batch=@()
      foreach($d in $delAll){
        $batch += $d
        if($batch.Count -ge 120){
          $pat='(' + (($batch | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')'
          $hits=@(& git -C $wt grep -l -E -- $pat HEAD 2>$null)
          foreach($h in $hits){ $hh=($h -replace '^HEAD:',''); foreach($dd in $batch){ if($hh -eq $dd -or $hh -like "*$dd"){ $referenced[$dd]=$true } } }
          $batch=@()
        }
      }
      if($batch.Count -gt 0){
        $pat='(' + (($batch | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')'
        $hits=@(& git -C $wt grep -l -E -- $pat HEAD 2>$null)
        foreach($h in $hits){ $hh=($h -replace '^HEAD:',''); foreach($dd in $batch){ if($hh -eq $dd -or $hh -like "*$dd"){ $referenced[$dd]=$true } } }
      }
      $restore=@(); $record=@()
      if($delAll.Count -gt 10 -and $referenced.Count -gt 0){ $restore=$delAll } else {
        foreach($d in $delAll){ if($referenced.ContainsKey($d)){ $restore += $d } else { $record += $d } }
      }
      if($restore.Count -gt 0){
        $pf=[System.IO.Path]::GetTempFileName()
        [System.IO.File]::WriteAllLines($pf, $restore, (New-Object System.Text.UTF8Encoding($false)))
        & git -C $wt restore --source=HEAD --staged --worktree --pathspec-from-file=$pf --pathspec-file-nul 2>&1 | Out-Null
        Remove-Item $pf -Force -ErrorAction SilentlyContinue
        $rec.restored += [ordered]@{ worktree=$wt; branch=$br; count=$restore.Count; files=($restore | Select-Object -First 8) }
      }
      if($record.Count -gt 0){
        $rec.deletedRecorded += [ordered]@{ worktree=$wt; branch=$br; count=$record.Count; files=($record | Select-Object -First 8) }
      }
    }
    # --- stage + commit ---
    & git -C $wt add -A -- . @excl 2>&1 | Out-Null
    foreach($h in $hold){ & git -C $wt reset -q -- $h 2>&1 | Out-Null }
    $staged=@(& git -C $wt diff --cached --name-only 2>$null)
    if($staged.Count -eq 0){
      $rec.notes += "nothing stageable in $(ShortName $wt) (branch $br)"
      continue
    }
    $topGroups = ($staged | ForEach-Object { ($_ -split '/')[0] } | Group-Object | Sort-Object Count -Descending | Select-Object -First 4 | ForEach-Object { "$($_.Name)($($_.Count))" }) -join ', '
    $msg = "closeout 2026-12-10: preserve outstanding work on $br [$($staged.Count) files; $topGroups]"
    $out=& git -C $wt commit --no-verify -m $msg 2>&1
    if($LASTEXITCODE -eq 0){
      $sha=(& git -C $wt rev-parse --short HEAD 2>$null)
      $rec.commits += [ordered]@{ worktree=$wt; branch=$br; sha=$sha; files=$staged.Count; top=$topGroups }
    } else {
      $rec.errors += "commit failed in $(ShortName $wt): " + (($out | Select-Object -Last 3) -join ' ')
    }
    foreach($h in $hold){
      $still=@(& git -C $wt status --porcelain -- $h 2>$null)
      if($still){ $rec.held += [ordered]@{ worktree=$wt; file=$h; reason='contains API credentials' } }
    }
  }

  W $rec
}
Write-Output 'COMMIT PHASE DONE'
