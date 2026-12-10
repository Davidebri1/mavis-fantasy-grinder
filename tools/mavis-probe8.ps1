$ErrorActionPreference='SilentlyContinue'
$f='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\lib\features\theme\premium_theme_market_view.dart'
$a=Get-Content -LiteralPath $f
for($i=286;$i -lt 380;$i++){ Write-Output (($i+1).ToString() + ': ' + $a[$i]) }