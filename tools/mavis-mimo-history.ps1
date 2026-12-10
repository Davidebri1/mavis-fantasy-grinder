$ErrorActionPreference='SilentlyContinue'
$mimo='C:\Users\D\Documents\collider-source-Mimo'
$path='third_party/memex/lib/data/services/gemini_auth_service.dart'
Write-Output '--- commits touching path in origin/main ---'
git -C $mimo log --oneline origin/main -- $path | Select-Object -First 10
Write-Output '--- commit details ---'
git -C $mimo log --format='%H %ci %s' -3 origin/main -- $path
Write-Output '--- is 3216630 in origin/main? ---'
git -C $mimo merge-base --is-ancestor 3216630 origin/main; Write-Output ("exit=" + $LASTEXITCODE)
Write-Output '--- origin/main recent history ---'
git -C $mimo log --oneline -8 origin/main
Write-Output '--- does the garbage file appear in the premium-fix merge? ---'
git -C $mimo log --format='%H %ci %s' --all --source -- $path 2>$null | Select-Object -First 12
