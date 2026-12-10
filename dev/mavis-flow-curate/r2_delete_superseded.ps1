
param(
  [Parameter(Mandatory=$true)][string]$KeysFile,
  [string]$Bucket = "collider-themes",
  [string]$Account = "2699adb1984283a8486bc169c8376a21",
  [switch]$DryRun
)
$ErrorActionPreference = 'Continue'
$keys = Get-Content $KeysFile -Raw | ConvertFrom-Json
$hdr = @{Authorization="Bearer $env:CLOUDFLARE_API_TOKEN"}
$res = Invoke-RestMethod -Uri "https://api.cloudflare.com/client/v4/accounts/$Account/r2/buckets/$Bucket/objects?per_page=1000" -Headers $hdr
$existing = @{}
foreach ($o in @($res.result)) { $existing[$o.key] = $o.size }
"BUCKET OBJECTS BEFORE: " + $existing.Count
foreach ($k in $keys) {
  if (-not $existing.ContainsKey($k)) { "SKIP (absent) $k"; continue }
  if ($DryRun) { "WOULD DELETE $k (" + $existing[$k] + " bytes)"; continue }
  & wrangler r2 object delete "$Bucket/$k" --remote 2>&1 | Out-Null
  if ($LASTEXITCODE -eq 0) { "DELETED $k" } else { "FAILED  $k" }
}
Start-Sleep -Seconds 2
$res2 = Invoke-RestMethod -Uri "https://api.cloudflare.com/client/v4/accounts/$Account/r2/buckets/$Bucket/objects?per_page=1000" -Headers $hdr
$after = @{}
foreach ($o in @($res2.result)) { $after[$o.key] = $o.size }
"BUCKET OBJECTS AFTER: " + $after.Count
foreach ($k in $keys) { if ($after.ContainsKey($k)) { "STILL PRESENT $k" } else { "GONE $k" } }
