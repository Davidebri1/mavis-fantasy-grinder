
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
$t = 'C:\Users\D\AppData\Local\Temp'
$kids = Get-ChildItem $t -Force -ErrorAction SilentlyContinue
'Temp child count: {0}' -f $kids.Count
$jobs=@()
foreach($k in $kids){ $jobs += Start-Job -ScriptBlock { param($p,$Dest)
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
  [pscustomobject]@{P=$p;B=$b} } -ArgumentList $k.FullName,$Dest }
$res = $jobs | Wait-Job | Receive-Job; $jobs | Remove-Job -Force
'Temp total: {0:N1} MB' -f ((($res | Measure-Object B -Sum).Sum)/1MB)
Write-Output "--- items newer than 23:00 today (audit window) ---"
$res | Sort-Object B -Descending | Select-Object -First 100 | ForEach-Object {
  $w = (Get-Item -LiteralPath $_.P -ErrorAction SilentlyContinue).LastWriteTime
  if($w -gt (Get-Date).Date.AddHours(23)){ '{0,10:N1} MB | {1:HH:mm} | {2}' -f ($_.B/1MB), $w, $_.P }
}
Write-Output "--- count of tiny PS-job-like temp dirs ---"
($res | Where-Object { $_.B -lt 5MB }).Count
