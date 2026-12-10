
$ErrorActionPreference = 'Continue'
function Call($m,$u,$b) {
  try {
    if ($b) { return Invoke-RestMethod -Method $m -Uri $u -Headers @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" } -ContentType 'application/json' -Body ($b | ConvertTo-Json -Compress -Depth 5) }
    return Invoke-RestMethod -Method $m -Uri $u -Headers @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
  } catch {
    $msg = ''
    if ($_.ErrorDetails -and $_.ErrorDetails.Message) { $msg = $_.ErrorDetails.Message }
    if (-not $msg) { $msg = $_.Exception.Message }
    Write-Output ("ERR $m $u :: " + $msg)
    return $null
  }
}
$v = Call 'GET' 'https://api.cloudflare.com/client/v4/user/tokens/verify'
if ($v) { Write-Output ("TOKEN status=" + $v.result.status) }
$z = Call 'GET' 'https://api.cloudflare.com/client/v4/zones?per_page=50'
if ($z) { Write-Output ("ZONES count=" + $z.result.Count); $z.result | ForEach-Object { Write-Output ("  " + $_.name + " [" + $_.status + "] ns=" + ($_.name_servers -join ',')) } }
$p = Call 'GET' 'https://api.cloudflare.com/client/v4/accounts/2699adb1984283a8486bc169c8376a21/pages/projects'
if ($p) { Write-Output ("PAGES: " + (($p.result | ForEach-Object { $_.name + '=' + $_.subdomain }) -join ', ')) }
$d = Call 'GET' 'https://api.cloudflare.com/client/v4/accounts/2699adb1984283a8486bc169c8376a21/workers/scripts'
if ($d) { Write-Output ("WORKERS: " + (($d.result | ForEach-Object { $_.id }) -join ', ')) }
