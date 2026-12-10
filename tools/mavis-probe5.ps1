$ErrorActionPreference='SilentlyContinue'
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
$f=$wt+'\lib\features\theme\premium_theme_market_view.dart'
$all=Get-Content $f
Write-Output '=== search title-ish sites ==='
Select-String -Path $f -Pattern 'displayName|themeName|name\)|Text\(|_exploded|Detail|detail' | Where-Object { $_.LineNumber -gt 560 -and $_.LineNumber -lt 800 } | ForEach-Object { $_.LineNumber.ToString() + ': ' + $_.Line.Trim() }
Write-Output '=== 600-700 ==='
$a=Get-Content $f
for($i=599;$i -lt 700;$i++){ Write-Output (($i+1).ToString() + ': ' + $a[$i]) }