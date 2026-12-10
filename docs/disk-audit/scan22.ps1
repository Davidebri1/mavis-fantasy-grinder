
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
Write-Output "=== C:\Users direct children ==="
Get-ChildItem 'C:\Users' -Force -ErrorAction SilentlyContinue | ForEach-Object {
  $s = if($_.PSIsContainer){ (Get-DirSize $_.FullName) } else { $_.Length }
  '{0,12:N1} MB | {1}' -f ($s/1MB), $_.FullName }
Write-Output ""
Write-Output "=== C:\Users\D direct children, >200MB, sorted ==="
$jobs=@()
foreach($k in (Get-ChildItem 'C:\Users\D' -Directory -Force -ErrorAction SilentlyContinue)){
  $jobs += Start-Job -ScriptBlock { param($p,$Dest)
    $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
    $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
    [pscustomobject]@{P=$p;B=$b} } -ArgumentList $k.FullName,$Dest
}
$res = $jobs | Wait-Job | Receive-Job; $jobs | Remove-Job -Force
$res | Sort-Object B -Descending | Select-Object -First 12 | ForEach-Object { '{0,12:N1} MB | {1}' -f ($_.B/1MB), $_.P }
Write-Output ""
Write-Output "=== AppData subdirs now ==="
foreach($p in @('C:\Users\D\AppData\Local','C:\Users\D\AppData\Roaming','C:\Users\D\AppData\LocalLow')){
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $p)/1MB), $p }
Write-Output ""
Write-Output "=== files >100MB written in last 2h under C:\Users (any) ==="
$cut=(Get-Date).AddHours(-2)
Get-ChildItem 'C:\Users' -File -Recurse -Force -ErrorAction SilentlyContinue -Depth 5 |
  Where-Object { $_.LastWriteTime -gt $cut -and $_.Length -gt 100MB } |
  Sort-Object LastWriteTime -Descending | Select-Object -First 12 | ForEach-Object {
  '{0,10:N1} MB | {1:HH:mm:ss} | {2}' -f ($_.Length/1MB), $_.LastWriteTime, $_.FullName }
Write-Output ""
Write-Output "=== free now ==="
'{0:N2} GB' -f ((Get-PSDrive C).Free/1GB)
