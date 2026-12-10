
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== Mimo state ==="
& git -C $m status --porcelain | Select-Object -First 8
Write-Output "-- local main --"
& git -C $m log --oneline -2 main
Write-Output "-- origin/main --"
& git -C $m log --oneline -1 origin/main
Write-Output "-- ahead/behind main vs origin/main --"
& git -C $m rev-list --left-right --count origin/main...main
Write-Output "-- merge-base --"
& git -C $m merge-base origin/main main
Write-Output ""
Write-Output "=== TRY: merge origin/main into main (dry run of the real thing) ==="
$out = & git -C $m merge --no-ff --no-edit --no-commit origin/main 2>&1
Write-Output ("exit=" + $LASTEXITCODE)
$out | Select-Object -First 15
Write-Output ""
Write-Output "=== state after (any MERGE_HEAD?) ==="
& git -C $m status --porcelain | Select-Object -First 10
$gd = & git -C $m rev-parse --path-format=absolute --git-dir
Write-Output ("MERGE_HEAD exists: " + (Test-Path (Join-Path $gd 'MERGE_HEAD')))
Write-Output ""
Write-Output "=== TRY: merge fix branch into main ==="
$out2 = & git -C $m merge --no-ff --no-edit --no-commit fix/premium-market-phone-layout 2>&1
Write-Output ("exit=" + $LASTEXITCODE)
$out2 | Select-Object -First 15
