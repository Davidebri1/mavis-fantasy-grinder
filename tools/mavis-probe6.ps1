$ErrorActionPreference='SilentlyContinue'
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
$f=$wt+'\lib\features\theme\premium_theme_market_view.dart'
$a=Get-Content $f
Write-Output '=== 700-800 (_displayName + _explodedView) ==='
for($i=699;$i -lt 800;$i++){ Write-Output (($i+1).ToString() + ': ' + $a[$i]) }
Write-Output '=== file length ==='
Write-Output $a.Count