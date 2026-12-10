$ErrorActionPreference='SilentlyContinue'
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
'=== worktree disk usage ==='
$s=(Get-ChildItem $wt -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
Write-Output ('  total = ' + [math]::Round($s/1MB,1) + ' MB')
foreach($d in @('.dart_tool','build','.git')){ if(Test-Path (Join-Path $wt $d)){ $q=(Get-ChildItem (Join-Path $wt $d) -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; Write-Output ('  ' + $d + ' = ' + [math]::Round($q/1MB,1) + ' MB') } else { Write-Output ('  ' + $d + ' MISSING') } }
'=== flutter availability ==='
where.exe flutter 2>&1 | Select-Object -First 2 | Out-String
$env:FLUTTER_ROOT
'=== capture script ==='
Get-Content (Join-Path $wt 'tool\mavis-capture-market-phone.mjs') -ErrorAction SilentlyContinue | Select-Object -First 45 | Out-String
'=== artifacts/qa ==='
Get-ChildItem (Join-Path $wt 'artifacts\qa') -Recurse -ErrorAction SilentlyContinue | Select-Object Name,Length | Out-String
'=== free space all drives ==='
Get-CimInstance Win32_LogicalDisk | Select-Object DeviceID,@{n='FreeGB';e={[math]::Round($_.FreeSpace/1GB,2)}} | Format-Table -AutoSize | Out-String