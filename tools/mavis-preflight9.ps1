
$ErrorActionPreference='SilentlyContinue'
Write-Output ("FREE_MB: " + [math]::Round((Get-PSDrive C).Free/1MB,1))
Write-Output "=== remaining chrome profile dirs (scratch, regenerable) ==="
$cands = @(
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\artifacts\qa\.chrome-preview-405',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\.chrome-measure',
 'C:\Users\D\Documents\gauntlet\.tmp_chrome_profile2',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\build',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\.dart_tool'
)
foreach($c in $cands){ if(Test-Path -LiteralPath $c){ $sz=0; Get-ChildItem -LiteralPath $c -Recurse -File -Force | ForEach-Object { $sz += $_.Length }; Write-Output ("  " + $c + " = " + [math]::Round($sz/1MB,1) + " MB") } }
Write-Output "=== node_modules dirs in scope repos (regenerable) ==="
$nm = @(
 'C:\Users\D\mavis-outlier\backend\django\node_modules',
 'C:\Users\D\Documents\collider_flutter_CLAUDE ARGON\node_modules',
 'C:\Users\D\Documents\gtoons\node_modules',
 'C:\Users\D\Documents\collider-source-Mimo\node_modules'
)
foreach($n in $nm){ if(Test-Path -LiteralPath $n){ $sz=0; Get-ChildItem -LiteralPath $n -Recurse -File -Force | ForEach-Object { $sz += $_.Length }; Write-Output ("  " + $n + " = " + [math]::Round($sz/1MB,1) + " MB") } }
