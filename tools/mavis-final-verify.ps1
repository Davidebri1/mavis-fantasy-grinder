$ErrorActionPreference='Stop'
try {
  $r = Invoke-WebRequest -Uri 'https://lp6plghlnkno0.space.mcode.io/' -UseBasicParsing -TimeoutSec 60
  Write-Output ('root: status ' + $r.StatusCode + ' | ' + $r.Headers['Content-Type'] + ' | ' + $r.RawContentLength + ' bytes | html=' + ($r.Content -match '<!doctype html'))
  $c = Invoke-WebRequest -Uri 'https://lp6plghlnkno0.space.mcode.io/mavis-git-closeout-table.csv' -UseBasicParsing -TimeoutSec 60
  Write-Output ('csv: status ' + $c.StatusCode + ' | ' + $c.RawContentLength + ' bytes | rows=' + (($c.Content -split "`n").Count))
  $m = Invoke-WebRequest -Uri 'https://lp6plghlnkno0.space.mcode.io/mavis-git-closeout-2026-12-10.md.txt' -UseBasicParsing -TimeoutSec 60
  Write-Output ('md: status ' + $m.StatusCode + ' | ' + $m.RawContentLength + ' bytes')
} catch { Write-Output ('ERROR ' + $_.Exception.Message) }
Write-Output '--- final repo checks ---'
Write-Output ('mavis-outlier main: ' + ((git -C 'C:\Users\D\mavis-outlier' rev-parse main) | Out-String).Trim())
Write-Output ('mavis-outlier status: [' + ((git -C 'C:\Users\D\mavis-outlier' status --porcelain=v1) | Out-String).Trim() + ']')
Write-Output ('mimo status: [' + ((git -C 'C:\Users\D\Documents\collider-source-Mimo' status --porcelain=v1) | Out-String).Trim() + ']')
Write-Output ('argon6420 status:')
git -C 'C:\Users\D\Documents\collider_flutter_ARGON_6420' status --porcelain=v1
