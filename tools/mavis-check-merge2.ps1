
$ErrorActionPreference='Continue'
$all = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-merge-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$m = @($all | ForEach-Object { @($_.merges).Count } | Measure-Object -Sum).Sum
$merged = @($all | ForEach-Object { @($_.merges | Where-Object { $_.result -eq 'merged' }).Count } | Measure-Object -Sum).Sum
$conf = @($all | ForEach-Object { @($_.merges | Where-Object { $_.result -ne 'merged' }).Count } | Measure-Object -Sum).Sum
Write-Output ("TOTAL merge attempts=" + $m + "  merged=" + $merged + "  conflict/not-merged=" + $conf)
Write-Output ""
Write-Output "=== per-repo summary ==="
foreach($o in $all){
  $mm = @($o.merges)
  $mg = @($mm | Where-Object { $_.result -eq 'merged' }).Count
  $cf = @($mm | Where-Object { $_.result -ne 'merged' }).Count
  Write-Output ("  " + $o.tag.PadRight(44) + " merged=" + $mg + " notMerged=" + $cf)
}
Write-Output ""
Write-Output "=== MIMO detail ==="
$mo = $all | Where-Object { $_.repo -like '*collider-source-Mimo*' }
@($mo.merges) | ForEach-Object { Write-Output ("   " + $_.branch + " -> " + $_.result + " " + $_.commit + " conflict=[" + $_.conflict + "]") }
Write-Output ("   notes: " + (@($mo.notes) -join ' | '))
