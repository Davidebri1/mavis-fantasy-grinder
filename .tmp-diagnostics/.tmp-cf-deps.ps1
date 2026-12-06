
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
$acc='2699adb1984283a8486bc169c8376a21'
$d = Invoke-RestMethod -Method 'GET' -Uri "https://api.cloudflare.com/client/v4/accounts/$acc/pages/projects/dreamtop" -Headers $hdr
Write-Output ("PRODUCTION branch=" + $d.result.production_branch + " latest=" + $d.result.latest_deployment.id + " env=" + $d.result.latest_deployment.environment)
$d.result.deployment_configs.production.compatibility_date
$deps = Invoke-RestMethod -Method 'GET' -Uri "https://api.cloudflare.com/client/v4/accounts/$acc/pages/projects/dreamtop/deployments" -Headers $hdr
$deps.result | Select-Object -First 6 | ForEach-Object { Write-Output ("DEP " + $_.id + " env=" + $_.environment + " branch=" + $_.deployment_trigger.metadata.branch + " status=" + $_.latest_stage.status + " created=" + $_.created_on) }
