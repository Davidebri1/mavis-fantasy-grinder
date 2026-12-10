
$ErrorActionPreference='Continue'
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
$zone = '1ffec36f30bfb60f2f121a013df49b0f'
try {
  $r = Invoke-RestMethod -Method 'GET' -Uri "https://api.cloudflare.com/client/v4/zones/$zone/workers/routes" -Headers $hdr
  Write-Output ("ROUTES success=" + $r.success + " count=" + $r.result.Count)
  $r.result | ForEach-Object { Write-Output ("  id=" + $_.id + " pattern=" + $_.pattern + " script=" + $_.script) }
} catch {
  $m=''; if ($_.ErrorDetails -and $_.ErrorDetails.Message){$m=$_.ErrorDetails.Message}; if(-not $m){$m=$_.Exception.Message}
  Write-Output ("ROUTES ERR: " + $m)
}
