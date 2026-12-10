
$ErrorActionPreference='Continue'
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
Write-Output "=== dry-run add with excludes (premium-market) ==="
& git -C $wt add -A --dry-run -- . ':(exclude,glob)**/.chrome-*/' ':(exclude,glob)**/.tmp_chrome_profile*/' 2>&1 | Select-Object -First 25
Write-Output "=== count of files that WOULD be staged ==="
$c = @(& git -C $wt add -A --dry-run -- . ':(exclude,glob)**/.chrome-*/' ':(exclude,glob)**/.tmp_chrome_profile*/' 2>$null)
Write-Output ("staged candidates: " + $c.Count)
Write-Output "=== does any .chrome- appear? ==="
$c | Where-Object { $_ -match 'chrome' } | Select-Object -First 5

Write-Output "=== mavis-outlier dry-run with excludes ==="
$m = @(& git -C 'C:\Users\D\mavis-outlier' add -A --dry-run -- . ':(exclude)mavis-chrome-alias/' ':(exclude,glob)**/.chrome-*/' ':(exclude)frontend/react/src/lib/mavis-sample.ts' 2>$null)
Write-Output ("staged candidates: " + $m.Count)
Write-Output "=== any chrome-alias in the list? (expect none) ==="
$m | Where-Object { $_ -match 'chrome-alias' } | Select-Object -First 3
Write-Output "=== any .chrome- ? (expect none) ==="
$m | Where-Object { $_ -match '\.chrome-' } | Select-Object -First 3
Write-Output "=== sample of real work in the list ==="
$m | Select-Object -First 8
