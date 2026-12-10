$ErrorActionPreference='SilentlyContinue'
$mimo='C:\Users\D\Documents\collider-source-Mimo'
$path='third_party/memex/lib/data/services/gemini_auth_service.dart'
Write-Output '--- ls-remote collider-source (main + heads) ---'
git -C $mimo ls-remote origin 2>$null | Select-String -Pattern 'refs/heads/main$|refs/heads/main/|collider-source-main-preserved|memex-dropin-mimo'
Write-Output '--- local main ---'
git -C $mimo rev-parse main
git -C $mimo ls-tree main -- $path
Write-Output '--- local main upstream? ---'
git -C $mimo for-each-ref --format='%(refname:short) %(upstream:short)' refs/heads/main refs/heads/feature/mavis-memex-dropin refs/heads/closeout/20261210-collider-source-main-preserved
Write-Output '--- fetch origin and check origin/main blob ---'
git -C $mimo fetch origin --prune 2>&1 | Select-Object -Last 5
git -C $mimo ls-tree origin/main -- $path
git -C $mimo ls-tree origin/collider-source-mimo/main -- $path
