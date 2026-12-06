
$ErrorActionPreference = 'Continue'
$zone = '1ffec36f30bfb60f2f121a013df49b0f'
$acc = '2699adb1984283a8486bc169c8376a21'
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
function Try-Call($m, $u, $b) {
  try {
    if ($b) { $r = Invoke-RestMethod -Method $m -Uri $u -Headers $hdr -ContentType 'application/json' -Body ($b | ConvertTo-Json -Compress -Depth 6) }
    else { $r = Invoke-RestMethod -Method $m -Uri $u -Headers $hdr }
    Write-Output ("OK $m $u => " + ($r | ConvertTo-Json -Compress -Depth 4).Substring(0, [Math]::Min(500, ($r | ConvertTo-Json -Compress -Depth 4).Length)))
  } catch {
    $msg = ''
    if ($_.ErrorDetails -and $_.ErrorDetails.Message) { $msg = $_.ErrorDetails.Message }
    if (-not $msg) { $msg = $_.Exception.Message }
    Write-Output ("FAIL $m $u => " + $msg)
  }
}
Try-Call 'GET' "https://api.cloudflare.com/client/v4/zones/$zone/dns_records"
Try-Call 'GET' "https://api.cloudflare.com/client/v4/zones/$zone"
Try-Call 'POST' "https://api.cloudflare.com/client/v4/zones/$zone/dns_records" @{ type='CNAME'; name='dreamtop.dpdns.org'; content='dreamtop.pages.dev'; ttl=1; proxied=$true }
Try-Call 'GET' "https://api.cloudflare.com/client/v4/accounts/$acc/pages/projects/dreamtop/deployments"
