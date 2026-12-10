
# Publish curated assets to the R2 bucket.
#   tier-N/images/<slug>.<ext>   tier-N/videos/<slug>.<ext>
# Pre-existence is decided by the Cloudflare REST objects listing, because
# 'wrangler r2 object get' reports MISSING even for keys that DO exist.
param(
  [Parameter(Mandatory=$true)][string]$Manifest,
  [string]$Bucket = "collider-themes",
  [string]$Account = "2699adb1984283a8486bc169c8376a21",
  [switch]$DryRun
)
$ErrorActionPreference = 'Continue'
$items = Get-Content $Manifest -Raw | ConvertFrom-Json

# authoritative existing-key set
$existing = @{}
try {
  $res = Invoke-RestMethod -Uri "https://api.cloudflare.com/client/v4/accounts/$Account/r2/buckets/$Bucket/objects?per_page=1000" -Headers @{Authorization="Bearer $env:CLOUDFLARE_API_TOKEN"}
  foreach ($o in @($res.result)) { $existing[$o.key] = $o.size }
} catch { "LIST FAILED: $($_.Exception.Message)" }
"EXISTING KEYS IN BUCKET: " + $existing.Count

$ok = 0; $skip = 0; $fail = 0; $bytes = 0
$report = @()
foreach ($it in $items) {
  $key = $it.key; $file = $it.file
  if (-not (Test-Path $file)) { $fail++; $report += [pscustomobject]@{key=$key;status="MISSING_LOCAL";bytes=0}; continue }
  $sz = (Get-Item $file).Length
  if ($existing.ContainsKey($key)) {
    if ([int64]$existing[$key] -eq $sz) { $skip++; $report += [pscustomobject]@{key=$key;status="ALREADY_IDENTICAL";bytes=$sz}; continue }
    $status = "OVERWRITE_DIFFERENT"
  } else { $status = "PUT" }
  if ($DryRun) { $report += [pscustomobject]@{key=$key;status="WOULD_$status";bytes=$sz}; continue }
  $out = & wrangler r2 object put "$Bucket/$key" --file "$file" --remote 2>&1
  if ($LASTEXITCODE -ne 0) { $fail++; $report += [pscustomobject]@{key=$key;status="PUT_FAILED";bytes=0}; continue }
  $ok++; $bytes += $sz
  $report += [pscustomobject]@{key=$key;status=$status;bytes=$sz}
  Write-Output ("PUT " + $key + " (" + [math]::Round($sz/1MB,1) + " MB)")
}
$report | Format-Table -AutoSize | Out-String -Width 160
"PUT=$ok SKIP=$skip FAIL=$fail BYTES=$bytes TOTAL=$($items.Count)"
