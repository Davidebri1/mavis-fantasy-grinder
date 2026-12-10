
$ErrorActionPreference='Continue'
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
$acc = '2699adb1984283a8486bc169c8376a21'
$zone = '1ffec36f30bfb60f2f121a013df49b0f'
function G($u){ try { return Invoke-RestMethod -Method 'GET' -Uri $u -Headers $hdr } catch { $m=''; if ($_.ErrorDetails -and $_.ErrorDetails.Message){$m=$_.ErrorDetails.Message}; if(-not $m){$m=$_.Exception.Message}; Write-Output ("ERR $u :: $m"); return $null } }
$sc = G "https://api.cloudflare.com/client/v4/accounts/$acc/workers/scripts/dreamtop-site/content"
if ($sc) {
  $txt = ($sc | Out-String)
  Write-Output ("WORKER CONTENT length=" + $txt.Length)
  Write-Output ("WORKER snippet: " + $txt.Substring(0, [Math]::Min(700, $txt.Length)))
}
$rt = G "https://api.cloudflare.com/client/v4/zones/$zone/workers/routes"
if ($rt) { $rt.result | ForEach-Object { Write-Output ("ROUTE pattern=" + $_.pattern + " script=" + $_.script) } }
$sd = G "https://api.cloudflare.com/client/v4/accounts/$acc/workers/subdomain"
if ($sd) { Write-Output ("WORKERS SUBDOMAIN: " + $sd.result.subdomain) }
