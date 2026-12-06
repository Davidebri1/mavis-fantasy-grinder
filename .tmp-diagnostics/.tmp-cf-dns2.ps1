
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
$zone = '1ffec36f30bfb60f2f121a013df49b0f'
try {
  $r = Invoke-RestMethod -Method 'Get' -Uri "https://api.cloudflare.com/client/v4/zones/$zone/dns_records" -Headers $hdr
  Write-Output ("COUNT=" + $r.result.Count)
  $r.result | ForEach-Object { Write-Output ("  id=" + $_.id + " type=" + $_.type + " name=" + $_.name + " content=" + $_.content + " proxied=" + $_.proxied) }
} catch { Write-Output ("ERR " + $_.Exception.Message) }
