
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
Write-Output "=== re-measure live-growth suspects ==="
foreach($p in @('C:\Users\D\AppData\Local\Temp','C:\Users\D\.minimax\v2\sessions','C:\Users\D\.minimax\v2\sqlite','C:\Users\D\.minimax\v2\assets','C:\Users\D\.minimax\scratch','C:\Users\D\Documents\Codex','C:\Users\D\AppData\Local\.dartServer','C:\Users\D\AppData\Local\uv\cache')){
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $p)/1MB), $p }
Write-Output ""
Write-Output "=== files modified in last 90 min under C:\Users\D (top 15 by size) ==="
$cut = (Get-Date).AddMinutes(-90)
Get-ChildItem 'C:\Users\D' -File -Recurse -Force -ErrorAction SilentlyContinue -Depth 5 |
  Where-Object { $_.LastWriteTime -gt $cut -and $_.Length -gt 5MB } |
  Sort-Object Length -Descending | Select-Object -First 15 |
  ForEach-Object { '{0,10:N1} MB | {1:HH:mm:ss} | {2}' -f ($_.Length/1MB), $_.LastWriteTime, $_.FullName }
Write-Output ""
Write-Output "=== newest large files, any path, last 3h ==="
$cut2 = (Get-Date).AddHours(-3)
Get-ChildItem 'C:\Users\D' -File -Recurse -Force -ErrorAction SilentlyContinue -Depth 4 |
  Where-Object { $_.LastWriteTime -gt $cut2 } |
  Sort-Object Length -Descending | Select-Object -First 12 |
  ForEach-Object { '{0,10:N1} MB | {1:HH:mm:ss} | {2}' -f ($_.Length/1MB), $_.LastWriteTime, $_.FullName }
