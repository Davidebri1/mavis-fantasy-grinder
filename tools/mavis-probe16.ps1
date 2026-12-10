$ErrorActionPreference='SilentlyContinue'
'=== running processes of interest ==='
Get-Process | Where-Object { $_.ProcessName -match 'flutter|dart|chrome|node|python|powershell|pwsh' } | Select-Object Id,ProcessName,StartTime | Sort-Object StartTime | Format-Table -AutoSize | Out-String
'=== recent file mtimes in premium-market worktree (last 40 min) ==='
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
$cut=(Get-Date).AddMinutes(-40)
Get-ChildItem $wt -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt $cut -and $_.FullName -notmatch '\\.dart_tool\\|\\build\\|\\artifacts\\qa\\.chrome' } | Sort-Object LastWriteTime -Descending | Select-Object -First 20 LastWriteTime,FullName | Format-Table -AutoSize | Out-String
'=== git status of worktree right now ==='
git -C $wt status --porcelain
'=== git log (any new commits?) ==='
git -C $wt log --oneline -3
'=== is there a build output newer than source? ==='
$src=(Get-Item (Join-Path $wt 'lib\features\theme\premium_theme_market_view.dart')).LastWriteTime
$js=(Get-Item (Join-Path $wt 'build\web\main.dart.js')).LastWriteTime
Write-Output ('  src=' + $src + ' build=' + $js + ' buildNewer=' + ($js -gt $src))