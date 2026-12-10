
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== origin/feature/mavis-memex-dropin vs local ==="
& git -C $m rev-parse origin/feature/mavis-memex-dropin
& git -C $m rev-parse feature/mavis-memex-dropin
Write-Output "-- counts behind/ahead --"
& git -C $m rev-list --left-right --count origin/feature/mavis-memex-dropin...feature/mavis-memex-dropin
Write-Output "-- commits on remote not local --"
& git -C $m log --oneline feature/mavis-memex-dropin..origin/feature/mavis-memex-dropin
Write-Output "-- commits local not remote --"
& git -C $m log --oneline origin/feature/mavis-memex-dropin..feature/mavis-memex-dropin
Write-Output ""
Write-Output "=== does the REMOTE memex branch contain the secret? ==="
$h = @(& git -C $m grep -l -I -E 'apps\.googleusercontent\.com|GOCSPX-[A-Za-z0-9_-]{10,}' origin/feature/mavis-memex-dropin 2>$null)
Write-Output ("secret files on remote memex branch: " + $h.Count)
$h | Select-Object -First 5
Write-Output ""
Write-Output "=== is origin/main clean of secrets? ==="
$h2 = @(& git -C $m grep -l -I -E 'apps\.googleusercontent\.com|GOCSPX-[A-Za-z0-9_-]{10,}' origin/main 2>$null)
Write-Output ("secret files on origin/main: " + $h2.Count)
Write-Output ""
Write-Output "=== local working tree state ==="
& git -C $m rev-parse --abbrev-ref HEAD
& git -C $m status --porcelain | Select-Object -First 8
Write-Output ("   dirty: " + @(& git -C $m status --porcelain).Count)
