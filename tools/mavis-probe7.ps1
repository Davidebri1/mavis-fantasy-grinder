$ErrorActionPreference='SilentlyContinue'
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
$f=$wt+'\lib\features\theme\premium_theme_market_view.dart'
$a=Get-Content $f
$def=(Select-String -Path $f -Pattern 'Widget _explodedView').LineNumber
Write-Output ('explodedView def line = ' + $def)
if($def){ for($i=$def-1;$i -lt [Math]::Min($def+90,$a.Count);$i++){ Write-Output (($i+1).ToString() + ': ' + $a[$i]) } }