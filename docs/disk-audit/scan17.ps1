
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
Write-Output "=== Temp breakdown by child (all) ==="
Get-ChildItem 'C:\Users\D\AppData\Local\Temp' -Force -ErrorAction SilentlyContinue | ForEach-Object {
  $s = if($_.PSIsContainer){ (Get-DirSize $_.FullName) } else { $_.Length }
  [pscustomobject]@{S=$s; P=$_.FullName; T=$_.LastWriteTime}
} | Sort-Object S -Descending | Select-Object -First 12 | ForEach-Object {
  '{0,12:N1} MB | {1:MM-dd HH:mm} | {2}' -f ($_.S/1MB), $_.T, $_.P }
Write-Output ""
Write-Output "=== .minimax\v2\sqlite breakdown ==="
Get-ChildItem 'C:\Users\D\.minimax\v2\sqlite' -Force -ErrorAction SilentlyContinue | Sort-Object Length -Descending | Select-Object -First 10 | ForEach-Object {
  '{0,12:N1} MB | {1:MM-dd HH:mm} | {2}' -f ($_.Length/1MB), $_.LastWriteTime, $_.FullName }
Write-Output ""
Write-Output "=== FREE SPACE TIMELINE SAMPLE ==="
1..3 | ForEach-Object {
  '{0:HH:mm:ss} free={1:N2} GB used={2:N2} GB' -f (Get-Date), ((Get-PSDrive C).Free/1GB), ((Get-PSDrive C).Used/1GB)
  Start-Sleep -Seconds 5
}
