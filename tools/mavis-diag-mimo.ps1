
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
$w='C:\Users\D\Documents\mavis-flutter-app-cloud-workspace-2026-12-07\mavis'
Write-Output "=== are these two the SAME GitHub repo? ==="
Write-Output ("Mimo origin:    " + (& git -C $m remote get-url origin 2>$null))
Write-Output ("workspace origin: " + (& git -C $w remote get-url origin 2>$null))
Write-Output ""
Write-Output "=== Mimo local main vs origin/main ==="
& git -C $m log --oneline -3 main
Write-Output "-- origin/main --"
& git -C $m log --oneline -3 origin/main
Write-Output "-- counts (behind<TAB>ahead) --"
& git -C $m rev-list --left-right --count origin/main...main
Write-Output "-- unique to LOCAL main --"
& git -C $m log --oneline origin/main..main
Write-Output ""
Write-Output "=== fix branch base ==="
& git -C $m merge-base origin/main fix/premium-market-phone-layout
& git -C $m rev-parse 969c975
Write-Output "-- is 969c975 an ancestor of origin/main? --"
& git -C $m merge-base --is-ancestor 969c975 origin/main; Write-Output ("exit=" + $LASTEXITCODE)
Write-Output ""
Write-Output "=== merge fix into origin/main (plumbing, test) ==="
$mt = & git -C $m merge-tree --write-tree --name-only origin/main fix/premium-market-phone-layout 2>&1
Write-Output ("exit=" + $LASTEXITCODE)
$mt | Select-Object -First 6
Write-Output ""
Write-Output "=== conflict between local main and origin/main ==="
$mt2 = & git -C $m merge-tree --write-tree --name-only main origin/main 2>&1
Write-Output ("exit=" + $LASTEXITCODE)
$mt2 | Select-Object -Skip 1 -First 10
