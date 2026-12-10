$ErrorActionPreference='SilentlyContinue'
$cands = @(
 'C:\Users\D\Desktop\dfs-optimizer-main',
 'C:\Users\D\Documents\dfs optimizer gemini\dfs-optimizer-main',
 'C:\Users\D\Documents\dfs-optimizer',
 'C:\Users\D\Documents\dfs optimizer gemini'
)
foreach ($c in $cands) {
  if (Test-Path (Join-Path $c '.git')) {
    $b = git -C $c branch --list 'fantasy-grinder-*' 2>$null
    Write-Output ("REPO: $c :: " + ($b -join ' | '))
  }
}
Write-Output '--- argon8474 preservation branches ---'
git -C 'C:\Users\D\Documents\collider_flutter_ARGON_8474' branch --list 'closeout/20261210-pre-secret-scrub-*' -v
Write-Output '--- argon6420 preservation branches ---'
git -C 'C:\Users\D\Documents\collider_flutter_ARGON_6420' branch --list 'closeout/20261210-pre-secret-scrub*' -v
Write-Output '--- argon8474 branches ---'
git -C 'C:\Users\D\Documents\collider_flutter_ARGON_8474' branch -v | Select-Object -First 30
