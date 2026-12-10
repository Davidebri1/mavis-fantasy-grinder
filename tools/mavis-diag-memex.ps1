
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== does pubspec reference third_party/memex? ==="
& git -C $m show main:pubspec.yaml 2>$null | Select-String -Pattern 'memex|third_party|path:' -Context 1,2 | Select-Object -First 15
Write-Output ""
Write-Output "=== does lib import from third_party/memex? ==="
& git -C $m grep -n "third_party/memex" main -- lib 2>$null | Select-Object -First 8
Write-Output ""
Write-Output "=== the flagged file, lines 10-22 ==="
& git -C $m show "85a8f0c:third_party/memex/lib/data/services/gemini_auth_service.dart" 2>$null | Select-Object -Skip 9 -First 13
Write-Output ""
Write-Output "=== who imports gemini_auth_service.dart inside the vendored tree? ==="
& git -C $m grep -ln "gemini_auth_service" 85a8f0c -- third_party/memex 2>$null | Select-Object -First 6
Write-Output ""
Write-Output "=== how big is that one file vs the rest of third_party ==="
$tp = @(& git -C $m ls-tree -r --name-only 85a8f0c -- third_party 2>$null)
Write-Output ("third_party files: " + $tp.Count)
