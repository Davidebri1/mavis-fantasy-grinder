
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
$zone = '1ffec36f30bfb60f2f121a013df49b0f'
$r = Invoke-RestMethod -Method 'GET' -Uri "https://api.cloudflare.com/client/v4/zones/$zone" -Headers $hdr
Write-Output ("ZONE status=" + $r.result.status + " fail_reason=" + $r.result.activation_failure_reason)
$acc='2699adb1984283a8486bc169c8376a21'
$d = Invoke-RestMethod -Method 'GET' -Uri "https://api.cloudflare.com/client/v4/accounts/$acc/pages/projects/dreamtop/domains" -Headers $hdr
$d.result | ForEach-Object { Write-Output ("PAGES DOMAIN " + $_.name + " status=" + $_.status + " " + $_.verification_data.error_message) }
