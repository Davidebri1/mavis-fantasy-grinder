$ErrorActionPreference='SilentlyContinue'
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
'=== premium-market-phone worktree: branch, status, diff ==='
git -C $wt status -sb
'--- diff stat vs HEAD ---'
git -C $wt diff --stat
'--- diff (tracked) ---'
git -C $wt diff -- lib/features/theme/premium_theme_market_view.dart | Select-Object -First 120
'--- untracked ---'
git -C $wt status --porcelain | Where-Object { $_ -like '?? *' }
'--- log ---'
git -C $wt log --oneline -3