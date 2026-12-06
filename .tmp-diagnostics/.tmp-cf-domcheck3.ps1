
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
$acc = '2699adb1984283a8486bc169c8376a21'
$r = Invoke-RestMethod -Method 'GET' -Uri "https://api.cloudflare.com/client/v4/accounts/$acc/pages/projects/dreamtop/domains" -Headers $hdr
$r.result | ForEach-Object { Write-Output ("DOMAIN " + $_.name + " status=" + $_.status + " verify=" + $_.verification_data.status + " " + $_.verification_data.error_message) }
