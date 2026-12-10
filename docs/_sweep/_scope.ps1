$c = Get-Content 'C:\Users\D\mavis-outlier\docs\_sweep\_state.txt' -Encoding UTF8
$cut = [datetime]'2026-10-14T00:00:00'
$inscope = @()
foreach ($line in $c) {
  $p = $line -split '\|'
  if ($p.Count -lt 7) { continue }
  if (-not $p[1]) { continue }
  try { $d = [datetime]$p[1] } catch { continue }
  if ($d -lt $cut) { continue }
  $inscope += $line
}
Write-Output ('IN-SCOPE count = ' + $inscope.Count)
Write-Output ''
foreach ($l in $inscope) {
  $p = $l -split '\|'
  Write-Output ($p[0])
  Write-Output ('    date=' + $p[1].Substring(0,10) + '  br=' + $p[3] + '  up=' + $p[4] + '  dirty=' + $p[5] + '  rem=' + $p[7])
}