
$ErrorActionPreference = 'Continue'
$zone = '1ffec36f30bfb60f2f121a013df49b0f'
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
function Post($u, $b) {
  try { return Invoke-RestMethod -Method 'Post' -Uri $u -Headers $hdr -ContentType 'application/json' -Body ($b | ConvertTo-Json -Compress -Depth 6) }
  catch {
    $m = ''
    if ($_.ErrorDetails -and $_.ErrorDetails.Message) { $m = $_.ErrorDetails.Message }
    if (-not $m) { $m = $_.Exception.Message }
    Write-Output ("ERR " + $u + " :: " + $m)
    return $null
  }
}
function Get($u) {
  try { return Invoke-RestMethod -Method 'Get' -Uri $u -Headers $hdr }
  catch { Write-Output ("ERR " + $u + " :: " + $_.Exception.Message); return $null }
}
$existing = Get "https://api.cloudflare.com/client/v4/zones/$zone/dns_records"
Write-Output ("EXISTING RECORDS: " + $existing.result.Count)
$existing.result | ForEach-Object { Write-Output ("  " + $_.type + " " + $_.name + " -> " + $_.content) }
$cname = Post "https://api.cloudflare.com/client/v4/zones/$zone/dns_records" @{ type = 'CNAME'; name = 'dreamtop.dpdns.org'; content = 'dreamtop.pages.dev'; ttl = 1; proxied = $true }
if ($cname) { Write-Output ("CNAME created: " + $cname.result.name + " -> " + $cname.result.content) }
