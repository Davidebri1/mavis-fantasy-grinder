$ErrorActionPreference='SilentlyContinue'
function DirSize($p){ if(Test-Path $p){ (Get-ChildItem $p -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum } else { 0 } }
'=== mavis-outlier untracked dirs (size MB) ==='
$p='C:\Users\D\mavis-outlier'
foreach($d in @('.mavis','.scratch','.worktrees','tmp','tools','mavis-chrome-alias','mavis-flow-library','mavis-market-poster-restore','docs\disk-audit\raw','docs\mavis-collider-comparison-2026-12-05','docs\mavis-collider-evaluation-aggregate-2026-12-06')){ $s=DirSize (Join-Path $p $d); Write-Output ('  ' + $d + ' = ' + [math]::Round($s/1MB,1) + ' MB') }
'=== chrome alias nature ==='
Get-ChildItem 'C:\Users\D\mavis-outlier\mavis-chrome-alias' -Recurse -Depth 2 -Force -ErrorAction SilentlyContinue | Select-Object -First 14 FullName | Out-String
'=== gtoons untracked asset size ==='
$g='C:\Users\D\Documents\gtoons'
$sz=(Get-ChildItem ($g+'\assets') -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
Write-Output ('  gtoons assets total = ' + [math]::Round($sz/1MB,1) + ' MB')
$u=@(& git -C $g status --porcelain | Where-Object { $_ -like '?? *' } | ForEach-Object { $_.Substring(3).Trim() })
Write-Output ('  untracked entries = ' + $u.Count)
'=== CROUTON_ALPHA 155 deletions: what are they? ==='
$c='C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA'
$d=@(& git -C $c status --porcelain | Where-Object { $_ -like ' D*' } | ForEach-Object { $_.Substring(3).Trim() })
Write-Output ('  deleted count = ' + $d.Count)
$d | Group-Object { ($_ -split '/')[0] } | ForEach-Object { '    ' + $_.Name + ' = ' + $_.Count }
'=== CLAUDE ARGON single deletion ==='
$a='C:\Users\D\Documents\collider_flutter_CLAUDE ARGON'
& git -C $a log --oneline -2 -- 'lib/core/theme/living_stardust_overlay.dart'