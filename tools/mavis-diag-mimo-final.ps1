
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
& git -C $m fetch origin 2>&1 | Out-Null
Write-Output "=== origin/main vs local main ==="
Write-Output ("origin/main = " + (& git -C $m rev-parse --short origin/main))
Write-Output ("local main  = " + (& git -C $m rev-parse --short main))
Write-Output "-- unique to local main --"
& git -C $m log --oneline origin/main..main
Write-Output "-- unique to origin/main --"
& git -C $m log --oneline main..origin/main | Select-Object -First 8
Write-Output ""
Write-Output "=== does origin/main already contain third_party/memex? ==="
$tp = @(& git -C $m ls-tree -r --name-only origin/main -- third_party 2>$null)
Write-Output ("origin/main third_party entries: " + $tp.Count)
Write-Output ""
Write-Output "=== merge local main into origin/main (clean?) ==="
$mt = @(& git -C $m merge-tree --write-tree --name-only origin/main main 2>&1)
Write-Output ("merge-tree exit=" + $LASTEXITCODE)
$mt | Select-Object -Skip 1 -First 12
