
$ErrorActionPreference='Continue'
$pm = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-pushmerge-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
Write-Output "=== sample merge records ==="
$pm | Where-Object { @($_.merges).Count -gt 0 } | Select-Object -First 2 | ForEach-Object {
  Write-Output ("REPO " + $_.tag)
  @($_.merges) | Select-Object -First 4 | ForEach-Object { Write-Output ("   branch=" + $_.branch + " result=" + $_.result + " conflict=[" + $_.conflict + "]") }
}
Write-Output ""
Write-Output "=== push failure reasons (unique) ==="
$fails = @()
foreach($o in $pm){ foreach($p in @($o.pushes)){ if(-not $p.ok){ $fails += $p.detail } } }
$fails | Group-Object | Sort-Object Count -Descending | Select-Object -First 8 | ForEach-Object { Write-Output ("  x" + $_.Count + "  " + $_.Name) }
Write-Output ""
Write-Output "=== MIMO repo record (the title fix target) ==="
$m = $pm | Where-Object { $_.repo -like '*collider-source-Mimo*' }
if($m){
  Write-Output ("tag=" + $m.tag)
  Write-Output ("notes: " + (@($m.notes) -join ' | '))
  Write-Output "-- pushes --"
  @($m.pushes) | ForEach-Object { Write-Output ("   " + $_.branch + " ok=" + $_.ok + " " + $_.detail) }
  Write-Output "-- merges --"
  @($m.merges) | ForEach-Object { Write-Output ("   " + $_.branch + " -> " + $_.result + " conflict=[" + $_.conflict + "]") }
}
