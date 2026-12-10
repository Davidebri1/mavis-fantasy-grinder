
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== does origin/main already contain third_party? ==="
$op = @(& git -C $m ls-tree -r --name-only origin/main -- third_party 2>$null)
Write-Output ("origin/main third_party entries: " + $op.Count)
$op | Select-Object -First 3
Write-Output "-- local main third_party --"
$lp = @(& git -C $m ls-tree -r --name-only main -- third_party 2>$null)
Write-Output ("local main third_party entries: " + $lp.Count)
$lp | Select-Object -First 3
Write-Output ""
Write-Output "=== what IS third_party? sample ==="
& git -C $m ls-tree -r --name-only main -- third_party 2>$null | Select-Object -First 8
Write-Output "-- size on disk --"
$tp='C:\Users\D\Documents\collider-source-Mimo\third_party'
if(Test-Path $tp){ $sz=0; Get-ChildItem -LiteralPath $tp -Recurse -File -Force | ForEach-Object { $sz += $_.Length }; Write-Output ("   on disk = " + [math]::Round($sz/1MB,1) + " MB") }
Write-Output ""
Write-Output "=== is third_party a git submodule / vendored dep? ==="
& git -C $m show main:third_party 2>$null | Select-Object -First 3
Write-Output "-- .gitmodules? --"
& git -C $m show main:.gitmodules 2>$null | Select-Object -First 8
Write-Output ""
Write-Output "=== conflict detail: main vs origin/main on .gitignore ==="
& git -C $m diff main origin/main -- .gitignore 2>$null | Select-Object -First 25
Write-Output ""
Write-Output "=== what did the WORKSPACE clone push (238d5fc) change? ==="
& git -C $m show --stat --pretty=format:'%h %s' 238d5fc 2>$null | Select-Object -First 12
