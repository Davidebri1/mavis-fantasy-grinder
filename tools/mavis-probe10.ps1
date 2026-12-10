$ErrorActionPreference='SilentlyContinue'
'=== AWS hit 1: COS_release main.dart.js ==='
$f1='C:\Users\D\Documents\collider_flutter__COS_release_20260929\main.dart.js'
$c=[System.IO.File]::ReadAllText($f1)
$m=[regex]::Match($c,'AKIA[0-9A-Z]{16}')
Write-Output ('  matched token = ' + $m.Value)
Write-Output ('  index = ' + $m.Index + ' of ' + $c.Length)
Write-Output ('  context: ' + $c.Substring([Math]::Max(0,$m.Index-60), 120))
'=== AWS hit 2: ticker-gallery.html ==='
$f2='C:\Users\D\Documents\Collider_source_v8.4\Collider Source COS\docs\screens\ticker-gallery.html'
$c2=[System.IO.File]::ReadAllText($f2)
$m2=[regex]::Match($c2,'AKIA[0-9A-Z]{16}')
Write-Output ('  matched token = ' + $m2.Value)
Write-Output ('  index = ' + $m2.Index + ' of ' + $c2.Length)
Write-Output ('  context: ' + $c2.Substring([Math]::Max(0,$m2.Index-60), 120))
'=== partition check: workspace dirs ==='
foreach($p in @('C:\Users\D\.workspace','C:\Users\D\coolider web lov\.workspace')){ Write-Output ($p + ' remotes=' + ((& git -C $p remote 2>$null) -join ',') + ' last=' + (& git -C $p log -1 --format='%cI %s' 2>$null)) }
'=== existing web builds available for screenshot ==='
foreach($p in @('C:\Users\D\Documents\collider-source-Mimo\web','C:\Users\D\Documents\collider_flutter_ARGON_6420\web','C:\Users\D\Documents\mavis-flutter-app-cloud-workspace-2026-12-07\mavis\web')){ if(Test-Path $p){ $s=(Get-ChildItem $p -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; Write-Output ('  ' + $p + ' = ' + [math]::Round($s/1MB,1) + ' MB, has index.html=' + (Test-Path (Join-Path $p 'index.html'))) } else { Write-Output ('  ' + $p + ' MISSING') } }
'=== mavis-flow-library internals ==='
Get-ChildItem 'C:\Users\D\mavis-outlier\mavis-flow-library' -Directory | ForEach-Object { $s=(Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; Write-Output ('  ' + $_.Name + ' = ' + [math]::Round($s/1MB,1) + ' MB, files=' + (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue).Count) }