
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== current state ==="
& git -C $m rev-parse --abbrev-ref HEAD
& git -C $m log --oneline -3
Write-Output "-- all branches with upstream --"
& git -C $m for-each-ref --format='%(refname:short) | %(committerdate:short) | upstream=%(upstream:short)' refs/heads 2>$null
Write-Output ""
Write-Output "=== chain from origin/main to local main ==="
& git -C $m rev-list --reverse origin/main..main 2>$null | ForEach-Object { Write-Output ("   " + $_ + " " + (& git -C $m log --oneline -1 $_)) }
Write-Output ""
Write-Output "=== is 85a8f0c (secret commit) on ANY remote? ==="
& git -C $m branch -r --contains 85a8f0c 2>&1
Write-Output ""
Write-Output "=== sibling branch chain ==="
& git -C $m rev-list --reverse main..feature/mavis-memex-dropin 2>$null | ForEach-Object { Write-Output ("   " + $_ + " " + (& git -C $m log --oneline -1 $_)) }
Write-Output ""
Write-Output "=== neutralised blob available? ==="
$neutral='third_party/memex/lib/data/services/gemini_auth_service.dart'
& git -C $m show "HEAD:$($neutral)" 2>$null | Select-Object -Skip 13 -First 10
