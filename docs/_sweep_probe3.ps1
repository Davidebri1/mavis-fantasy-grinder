$ErrorActionPreference='SilentlyContinue'
Write-Output '### opencode worktree dirs'
Get-ChildItem -LiteralPath 'C:/Users/D/.local/share/opencode/worktree' -Directory | ForEach-Object {
  Write-Output (' DIR ' + $_.FullName)
  Get-ChildItem -LiteralPath $_.FullName -Directory | ForEach-Object { Write-Output ('   ' + $_.Name + ' gitfile=' + (Test-Path (Join-Path $_.FullName '.git'))) }
}
Write-Output '### glm533flash-closeout compare (Documents vs opencode)'
$a = 'C:/Users/D/Documents/glm533flash-collider-files'
$b = 'C:/Users/D/.local/share/opencode/worktree/c105e5fa0c05ccd77deee8aee0db82f35cd05998/glm533flash-closeout'
foreach ($d in @($a,$b)) {
  Write-Output ('  ' + $d + ' exists=' + (Test-Path -LiteralPath $d))
  if (Test-Path -LiteralPath $d) {
    $n = @(Get-ChildItem -LiteralPath $d -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\.git($|\\)' }).Count
    Write-Output ('    files=' + $n)
    git -C $d status --short | Select-Object -First 8
  }
}
Write-Output '### PUSH AUTH test (new branch, dry run)'
git -C 'C:/Users/D/Documents/collider-source-Mimo' push --dry-run origin HEAD:refs/heads/sweep-auth-probe-2026-12-10 2>&1 | Select-Object -First 10
Write-Output 'exit=' + $LASTEXITCODE
Write-Output '### credential helper'
git config --global --get credential.helper
git config --get credential.helper
Write-Output '### autocrlf'
git config --global --get core.autocrlf
Write-Output '### mavis-collider-6420 artifacts repo: is diff whitespace-only?'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474/artifacts/mavis-collider-6420' diff --stat --ignore-all-space -- lib/main.dart
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474/artifacts/mavis-collider-6420' diff --numstat -- lib/main.dart
Write-Output '### CLAUDE ARGON dev/review contents'
Get-ChildItem -LiteralPath 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON/dev/review' -File -Force | Select-Object -First 12 | ForEach-Object { Write-Output ('  ' + $_.Length + ' ' + $_.Name) }
Write-Output '### gtoons untracked category counts'
git -C 'C:/Users/D/Documents/gtoons' ls-files --others --exclude-standard | ForEach-Object { if ($_ -match '^(lib/web/assets/[^/]+|assets/[^/]+|scripts)/') { $Matches[1] } else { ($_ -split '/')[0] } } | Group-Object | Sort-Object Count -Descending | ForEach-Object { Write-Output ('  ' + $_.Name + ' ' + $_.Count) }
