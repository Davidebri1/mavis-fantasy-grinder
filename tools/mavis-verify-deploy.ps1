$ErrorActionPreference='Stop'
try {
  $r = Invoke-WebRequest -Uri 'https://lp6plghlnkno0.space.mcode.io/' -UseBasicParsing -TimeoutSec 60
  Write-Output ('status: ' + $r.StatusCode)
  Write-Output ('content-type: ' + $r.Headers['Content-Type'])
  Write-Output ('bytes: ' + $r.RawContentLength)
  Write-Output ('first 120: ' + $r.Content.Substring(0,120))
  Write-Output ('has table rows: ' + ($r.Content -match 'fix/premium-market-phone-layout'))
} catch {
  Write-Output ('ERROR: ' + $_.Exception.Message)
}
