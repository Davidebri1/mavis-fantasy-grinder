
$ErrorActionPreference = 'Continue'
$names = @('dreamtop.dpdns.org','dreamtop.us.kg','dreamtop.xx.kg','dreamtop.qd.je','dreamtop.qzz.io')
foreach ($n in $names) {
  $body = @{ name = $n } | ConvertTo-Json -Compress
  try {
    $r = Invoke-RestMethod -Method Post -Uri 'https://api.cloudflare.com/client/v4/zones' -Headers @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" } -ContentType 'application/json' -Body $body -ErrorAction Stop
    Write-Output ("$n => OK id=" + $r.result.id + " ns=" + ($r.result.name_servers -join ','))
  } catch {
    $msg = ''
    if ($_.ErrorDetails -and $_.ErrorDetails.Message) { $msg = $_.ErrorDetails.Message }
    if (-not $msg) { $msg = $_.Exception.Message }
    Write-Output ("$n => FAIL " + $msg)
  }
}
