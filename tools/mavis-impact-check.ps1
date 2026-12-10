$ErrorActionPreference='SilentlyContinue'
$mimo='C:\Users\D\Documents\collider-source-Mimo'
$path='third_party/memex/lib/data/services/gemini_auth_service.dart'
Write-Output '--- full-history of path in origin/main ---'
git -C $mimo log --full-history --oneline origin/main -- $path | Select-Object -First 8
Write-Output '--- local main vs origin/main ---'
Write-Output ("ahead: " + ((git -C $mimo rev-list --count origin/main..main) -join ''))
Write-Output ("behind: " + ((git -C $mimo rev-list --count main..origin/main) -join ''))
Write-Output '--- decimal-dump files in origin/main tree ---'
git -C $mimo grep -l -I -E '^[0-9]{3,}$' origin/main -- 2>$null | Select-Object -First 30
Write-Output '--- analysis_options exclude? ---'
git -C $mimo show origin/main:analysis_options.yaml 2>$null | Select-Object -First 25
Write-Output '--- is memex referenced from lib/? ---'
git -C $mimo grep -l -I 'memex' origin/main -- lib 2>$null | Select-Object -First 10
