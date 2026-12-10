$ErrorActionPreference='SilentlyContinue'
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
$f=$wt+'\lib\features\theme\premium_theme_market_view.dart'
$all=Get-Content $f
'=== lines 440-480 (layout math) ==='
$all[439..479] | ForEach-Object -Begin {$i=440} -Process { $i.ToString() + ': ' + $_ }
'=== lines 500-600 (title + labels) ==='
$all[499..599] | ForEach-Object -Begin {$i=500} -Process { $i.ToString() + ': ' + $_ }