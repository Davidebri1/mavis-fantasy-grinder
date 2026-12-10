
$ErrorActionPreference = 'Continue'
$acc = '2699adb1984283a8486bc169c8376a21'
function Call($u) {
  try { return Invoke-RestMethod -Method 'GET' -Uri $u -Headers @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" } }
  catch { Write-Output ("ERR $u :: " + $_.Exception.Message); return $null }
}
foreach ($name in @('dreamtop','dreamtop-web','dreamtop-live')) {
  $p = Call "https://api.cloudflare.com/client/v4/accounts/$acc/pages/projects/$name"
  if ($p) {
    Write-Output ("PROJECT $name subdomain=" + $p.result.subdomain + " domains=" + (($p.result.domains | ForEach-Object { $_.name }) -join ',') + " created=" + $p.result.created_on)
  }
}
$zones = Call "https://api.cloudflare.com/client/v4/zones?per_page=50"
foreach ($z in $zones.result) {
  Write-Output ("ZONE " + $z.name + " status=" + $z.status + " id=" + $z.id)
}
