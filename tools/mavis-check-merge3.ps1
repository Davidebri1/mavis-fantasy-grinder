
$ErrorActionPreference='Continue'
$all = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-merge-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$m = @($all | ForEach-Object { @($_.merges).Count } | Measure-Object -Sum).Sum
$mg = @($all | ForEach-Object { @($_.merges | Where-Object { $_.result -eq 'merged' }).Count } | Measure-Object -Sum).Sum
$cf = @($all | ForEach-Object { @($_.merges | Where-Object { $_.result -ne 'merged' }).Count } | Measure-Object -Sum).Sum
Write-Output ("MERGE ATTEMPTS=$m  merged=$mg  notMerged=$cf")
Write-Output ""
Write-Output "=== default-branch push results ==="
foreach($o in $all){
  $n = @($o.notes | Where-Object { $_ -like 'default push:*' -or $_ -like '*DIVERGED*' })
  if($n.Count -gt 0){ Write-Output ("  " + $o.tag.PadRight(44) + ($n -join ' ; ')) }
}
Write-Output ""
Write-Output "=== merged branches per repo ==="
foreach($o in $all){
  $mm=@($o.merges | Where-Object { $_.result -eq 'merged' })
  if($mm.Count -gt 0){ Write-Output ("  " + $o.tag.PadRight(44) + "merged " + $mm.Count + ": " + (($mm | ForEach-Object { $_.branch }) -join ', ')) }
}
