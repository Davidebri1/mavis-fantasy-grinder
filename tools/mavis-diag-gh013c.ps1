
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== HEAD now ==="
& git -C $m log --oneline -2
Write-Output "-- is old 85a8f0c still reachable from main? --"
& git -C $m merge-base --is-ancestor 85a8f0c main 2>$null; Write-Output ("exit=" + $LASTEXITCODE)
Write-Output "-- branches still pointing at the OLD commit --"
& git -C $m branch --contains 85a8f0c 2>&1
Write-Output ""
Write-Output "=== FULL push error (all lines) ==="
$out = @(& git -C $m push origin "main:refs/heads/closeout/20261210-collider-source-main-preserved" 2>&1)
Write-Output ("exit=" + $LASTEXITCODE)
foreach($l in $out){ $s = $l.ToString(); if($s -match 'remote:|path:|commit:|Google|OAuth|Client|Secret|violation|rejected'){ Write-Output ("  " + $s) } }
Write-Output ""
Write-Output "=== does the client ID literal remain in HEAD? ==="
& git -C $m grep -n -I -E 'apps\.googleusercontent\.com' HEAD -- third_party/memex/lib/data/services/gemini_auth_service.dart 2>$null | Select-Object -First 4
