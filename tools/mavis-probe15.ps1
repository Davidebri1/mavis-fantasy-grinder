$ErrorActionPreference='SilentlyContinue'
'=== who owns collider_source_builds/argon-port-argon ? ==='
foreach($w in @('argon-port-argon','argon-port-flash','argon-port-gemini','flash41923')){
  $p='C:\Users\D\Documents\collider_source_builds\'+$w
  if(Test-Path (Join-Path $p '.git')){ Write-Output ('  ' + $w + ' .git -> ' + ((Get-Content (Join-Path $p '.git') -Raw).Trim())) }
}
'=== ARGON_8474 worktree admin entries for those paths ==='
git -C 'C:\Users\D\Documents\collider_flutter_ARGON_8474' worktree list --porcelain | Select-String -Pattern 'collider_source_builds|worktree|HEAD|branch' | Select-Object -First 24 | Out-String
'=== small scratch dirs in mavis-outlier ==='
foreach($d in @('tmp','.scratch')){ Write-Output ('  -- ' + $d); Get-ChildItem ('C:\Users\D\mavis-outlier\'+$d) -Recurse -File -Force -ErrorAction SilentlyContinue | Select-Object -First 8 Name,Length | Out-String }
'=== .py and .tmp_probe.py content ==='
Get-Content 'C:\Users\D\mavis-outlier\.py' -TotalCount 8 | Out-String
Get-Content 'C:\Users\D\mavis-outlier\.tmp_probe.py' -TotalCount 6 | Out-String
'=== gtoons .git size ==='
$g='C:\Users\D\Documents\gtoons'; Write-Output ('  .git = ' + [math]::Round((Get-ChildItem ($g+'\.git') -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum/1MB,1) + ' MB')
'=== build freshness for premium-market worktree ==='
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
foreach($f in @('lib\features\theme\premium_theme_market_view.dart','build\web\main.dart.js','build\web\flutter_bootstrap.js','artifacts\qa\before.png','artifacts\qa\before.json')){ $q=Join-Path $wt $f; if(Test-Path $q){ Write-Output ('  ' + $f + ' = ' + (Get-Item $q).LastWriteTime) } else { Write-Output ('  ' + $f + ' MISSING') } }
'=== before.json probe ==='
Get-Content (Join-Path $wt 'artifacts\qa\before.json') -ErrorAction SilentlyContinue | Out-String