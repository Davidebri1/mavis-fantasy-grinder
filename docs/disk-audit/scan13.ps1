
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
$all = Get-ChildItem -LiteralPath 'C:\Users\D' -Directory -Force -ErrorAction SilentlyContinue
$jobs=@()
foreach($k in $all){
  $jobs += Start-Job -ScriptBlock { param($p,$Dest)
    $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
    $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
    [pscustomobject]@{P=$p;B=$b} } -ArgumentList $k.FullName,$Dest
}
$res = $jobs | Wait-Job | Receive-Job
$jobs | Remove-Job -Force
$res | Sort-Object B -Descending | Where-Object { $_.B -gt 50MB } | ForEach-Object { '{0,12:N1} MB | {1}' -f ($_.B/1MB), $_.P }
'TOTAL C:\Users\D = {0:N1} GB' -f ((($res | Measure-Object B -Sum).Sum)/1GB)
