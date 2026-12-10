$ErrorActionPreference='Continue'
$ProgressPreference='SilentlyContinue'
$LOG='C:\Users\D\mavis-outlier\tools\mavis-final-commit.jsonl'
if(Test-Path $LOG){ Remove-Item $LOG -Force }
function W($o){ Add-Content -Path $LOG -Value ($o | ConvertTo-Json -Compress -Depth 6) -Encoding utf8 }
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
 'C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3' = @('tools/collider_config.py','web/configurator.html')
}
$CRED = @('tools/collider_config.py','web/configurator.html','scripts/vision-config.ps1')
$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json
foreach($r in $repos){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  if($common -ne $gd){ continue }
  $rec=[ordered]@{ repo=$p; commits=@(); held=@(); notes=@() }
  $excl=@($GLOBAL_EX); if($REPO_EX.ContainsKey($p)){ $excl += $REPO_EX[$p] }
  $hold=@(); if($HOLD.ContainsKey($p)){ $hold=$HOLD[$p] }
  foreach($c in $CRED){ if((Test-Path -LiteralPath (Join-Path $p ($c -replace '/','\'))) -and ($hold -notcontains $c)){ $hold += $c } }
  foreach($wt in @(& git -C $p worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) })){
    if(-not (Test-Path $wt)){ continue }
    $st=@(& git -C $wt status --porcelain 2>$null)
    if($st.Count -eq 0){ continue }
    $br=(& git -C $wt rev-parse --abbrev-ref HEAD 2>$null)
    if($br -eq 'HEAD'){ $rec.notes += ('detached worktree skipped: ' + $wt); continue }
    & git -C $wt add -A -- . @excl 2>&1 | Out-Null
    foreach($h in $hold){ & git -C $wt reset -q -- $h 2>&1 | Out-Null }
    $staged=@(& git -C $wt diff --cached --name-only 2>$null)
    if($staged.Count -eq 0){ continue }
    $msg='closeout 2026-12-10 (pass 2): preserve remaining outstanding work on ' + $br + ' [' + $staged.Count + ' files]'
    $out=& git -C $wt commit --no-verify -m $msg 2>&1
    if($LASTEXITCODE -eq 0){
      $sha=(& git -C $wt rev-parse --short HEAD 2>$null)
      $rec.commits += [ordered]@{ worktree=$wt; branch=$br; sha=$sha; files=$staged.Count }
    } else { $rec.notes += ('commit failed in ' + $wt + ': ' + (($out | Select-Object -Last 2) -join ' ')) }
    foreach($h in $hold){
      $still=@(& git -C $wt status --porcelain -- $h 2>$null)
      if($still){ $rec.held += [ordered]@{ worktree=$wt; file=$h } }
    }
  }
  W $rec
}
Write-Output 'FINAL COMMIT PASS DONE'