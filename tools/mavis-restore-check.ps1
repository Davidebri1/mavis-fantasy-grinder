$ErrorActionPreference='SilentlyContinue'
$rows = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$tot=0; $d=0; $h=0; $c=0; $f=0
foreach ($r in $rows) {
  $tot += @($r.restored).Count
  $d += @($r.deletedRecorded).Count
  $h += @($r.held).Count
  $c += @($r.commits).Count
  foreach ($cc in $r.commits) { $f += [int]$cc.files }
  if (@($r.restored).Count -gt 0) { Write-Output ($r.repo + ' :: restored=' + @($r.restored).Count + ' deleted=' + @($r.deletedRecorded).Count + ' held=' + @($r.held).Count) }
}
Write-Output ("TOTAL restored=" + $tot + " deleted=" + $d + " held=" + $h + " commits=" + $c + " files=" + $f)
Write-Output '--- sample restored entry ---'
foreach ($r in $rows) { if (@($r.restored).Count -gt 0) { Write-Output ($r.repo + ' -> ' + ($r.restored | Select-Object -First 3 | ConvertTo-Json -Compress)); break } }
Write-Output '--- sample held entry ---'
foreach ($r in $rows) { if (@($r.held).Count -gt 0) { Write-Output ($r.repo + ' -> ' + ($r.held | ConvertTo-Json -Compress)) } }
