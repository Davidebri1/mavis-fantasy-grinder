# Publish the restored market posters back to the R2 bucket collider-themes.
# mavis (2026-12-10). Dry run unless -Publish is given. Nothing is published without that switch.
#
# The rule this enforces (2 Oct 2026): a wall poster's short side is never below 1440.
# A poster that fails the floor is NOT published. It is reported and left on disk.
#
#   .mavis_publish_market_posters.ps1                      # dry run: prints the plan
#   .mavis_publish_market_posters.ps1 -Publish             # uploads to R2
param(
  [switch]$Publish,
  [string]$Bucket = "collider-themes",
  [string]$Account = "2699adb1984283a8486bc169c8376a21",
  [int]$Floor = 1440
)
$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$report = Get-Content (Join-Path $root "restore-report.json") -Raw | ConvertFrom-Json

$plan = @()
foreach ($t in $report.themes) {
  if (-not $t.restored_path) { $plan += [pscustomobject]@{ key=$t.image_key; status="NO_LOCAL_FILE"; before="$($t.published_px -join 'x')"; after="-"; bytes=0; note=$t.error }; continue }
  if (-not (Test-Path $t.restored_path)) { $plan += [pscustomobject]@{ key=$t.image_key; status="MISSING_LOCAL"; before="$($t.published_px -join 'x')"; after="$($t.restored_px -join 'x')"; bytes=0; note="file gone" }; continue }
  if (-not $t.restored_short_side_ok) { $plan += [pscustomobject]@{ key=$t.image_key; status="BLOCKED_BELOW_FLOOR"; before="$($t.published_px -join 'x')"; after="$($t.restored_px -join 'x')"; bytes=0; note="short side $($t.restored_short_side) < $Floor" }; continue }
  $sz = (Get-Item $t.restored_path).Length
  # The tag is the poster's OWN resolution, measured from the file. It is never copied from the video.
  $ss = [int]$t.restored_short_side
  $resTag = if ($ss -ge 2160) { "4K" } else { "$($ss)p" }
  $title = ($t.slug -replace '-', ' ')
  $title = (Get-Culture).TextInfo.ToTitleCase($title)
  $meta = "tags=$resTag,wallpaper,jpg,title:$title"
  $plan += [pscustomobject]@{ key=$t.image_key; status="READY"; before="$($t.published_px -join 'x')"; after="$($t.restored_px -join 'x')"; bytes=$sz; note=$meta; file=$t.restored_path }
}

$plan | Format-Table -AutoSize | Out-String -Width 220
$ready = @($plan | Where-Object { $_.status -eq "READY" })
"READY=$($ready.Count)  BLOCKED=$(@($plan | Where-Object { $_.status -like 'BLOCKED*' }).Count)  TOTAL=$($plan.Count)"
"BYTES_TO_UPLOAD=" + (($ready | Measure-Object -Property bytes -Sum).Sum)

if (-not $Publish) {
  "DRY RUN - nothing was uploaded. Re-run with -Publish to put these in the bucket."
  return
}
$ok = 0; $fail = 0
foreach ($p in $ready) {
  $out = & wrangler r2 object put "$Bucket/$($p.key)" --file $p.file --remote --custom-metadata $p.note 2>&1
  if ($LASTEXITCODE -eq 0) { $ok++; "PUT $($p.key)  ($([math]::Round($p.bytes/1MB,2)) MB)  $($p.after)" }
  else { $fail++; "FAIL $($p.key) : $($out -join ' ')" }
}
"PUBLISHED=$ok FAILED=$fail"
