
$ErrorActionPreference='Continue'
Write-Output "=== final-push.jsonl: pushed counts ==="
$fp = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-final-push.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
Write-Output ("records=" + $fp.Count)
Write-Output ("total pushed entries=" + (($fp | ForEach-Object { @($_.pushed).Count } | Measure-Object -Sum).Sum))
Write-Output ("total skipped entries=" + (($fp | ForEach-Object { @($_.skipped).Count } | Measure-Object -Sum).Sum))
$fp | Select-Object -First 3 | ForEach-Object { Write-Output ("  " + (Split-Path $_.repo -Leaf) + " pushed=" + @($_.pushed).Count + " skipped=" + @($_.skipped).Count) }
Write-Output ""
Write-Output "=== EARLIER push/merge phase log (mavis-pushmerge-results.jsonl) ==="
if(Test-Path 'C:\Users\D\mavis-outlier\tools\mavis-pushmerge-results.jsonl'){
  $pm = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-pushmerge-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
  Write-Output ("records=" + $pm.Count)
  Write-Output ("total pushes OK=" + (($pm | ForEach-Object { @($_.pushes | Where-Object { $_.ok }).Count } | Measure-Object -Sum).Sum))
}
