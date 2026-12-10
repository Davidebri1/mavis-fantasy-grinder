$ErrorActionPreference='Stop'
$head = Get-Content 'C:\Users\D\mavis-outlier\tools\_report_head.md' -Raw
$old = '| branches with local commits not yet on the remote | 1 |'
$new = '| branches with local commits not yet on the remote | 0 (the one flagged branch, glm/spatial-consistency, is in sync after a fresh fetch) |'
if ($head.Contains($old)) { $head = $head.Replace($old,$new); Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_report_head.md' -Value $head -Encoding UTF8; Write-Output 'patched' } else { Write-Output 'pattern not found' }