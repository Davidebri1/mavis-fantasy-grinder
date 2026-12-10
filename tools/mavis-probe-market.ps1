$ErrorActionPreference='SilentlyContinue'
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
'=== premium market files at live main (969c975) ==='
Get-ChildItem ($wt+'\lib\features\theme') -Filter '*market*' | Select-Object Name,Length | Out-String
'=== photo2 strings: category pills / search hint ==='
Get-ChildItem ($wt+'\lib') -Recurse -Filter '*.dart' | Select-String -Pattern 'Spatial Rooms|Nature & Sea|Sci-Fi & Cosmos|All Themes|Search premium themes' | ForEach-Object { $_.Path.Replace($wt,'') +':' + $_.LineNumber + ': ' + $_.Line.Trim() } | Select-Object -First 20
'=== photo3 strings: counter / subtitle ==='
Get-ChildItem ($wt+'\lib') -Recurse -Filter '*.dart' | Select-String -Pattern 'of 05|Aerial view' | ForEach-Object { $_.Path.Replace($wt,'') +':' + $_.LineNumber + ': ' + $_.Line.Trim() } | Select-Object -First 20
'=== title block in LIVE main ==='
Select-String -Path ($wt+'\lib\features\theme\premium_theme_market_view.dart') -Pattern '_displayName\(selected\)|stageTop - 56|Alignment.bottomCenter|TextAlign.center|labelsTop' | Select-Object -First 25 | ForEach-Object { $_.LineNumber.ToString() + ': ' + $_.Line.Trim() }