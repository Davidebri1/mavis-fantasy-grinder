
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
$acc = '2699adb1984283a8486bc169c8376a21'
try {
  $r = Invoke-RestMethod -Method 'GET' -Uri "https://api.cloudflare.com/client/v4/accounts/$acc/pages/projects/dreamtop/domains" -Headers $hdr
  $r.result | ForEach-Object { Write-Output ("DOMAIN " + $_.name + " status=" + $_.status); Write-Output ("  verification=" + ($_.verification_data | ConvertTo-Json -Compress -Depth 5)); Write-Output ("  validation=" + ($_.validation_data | ConvertTo-Json -Compress -Depth 5)); Write-Output ("  ca=" + $_.certificate_authority) }
} catch { Write-Output ("ERR " + $_.Exception.Message) }
