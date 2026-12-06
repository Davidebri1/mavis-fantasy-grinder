
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
$zone='1ffec36f30bfb60f2f121a013df49b0f'
$acc='2699adb1984283a8486bc169c8376a21'
$r = Invoke-RestMethod -Method 'GET' -Uri "https://api.cloudflare.com/client/v4/zones/$zone" -Headers $hdr
Write-Output ("ZONE " + $r.result.status)
$d = Invoke-RestMethod -Method 'GET' -Uri "https://api.cloudflare.com/client/v4/accounts/$acc/pages/projects/dreamtop/domains" -Headers $hdr
Write-Output ("PAGES " + $d.result[0].name + " " + $d.result[0].status)
