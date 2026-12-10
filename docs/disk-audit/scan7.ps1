
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
function Kids($par,$top){
  Write-Output "### $par"
  Get-ChildItem -LiteralPath $par -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
  Write-Output ""
}
Kids 'C:\Users\D\Documents\collider_flutter_ARGON_8474\build' 12
Kids 'C:\Users\D\Documents\collider_flutter_ARGON_8474\build\web' 12
Kids 'C:\Users\D\Documents\collider_flutter_ARGON_8474\.dart_tool' 12
Write-Output "=== ARCHIVES >= 50MB across Documents / Downloads / Desktop / mavis-outlier ==="
$roots = @('C:\Users\D\Documents','C:\Users\D\Downloads','C:\Users\D\Desktop','C:\Users\D\mavis-outlier','C:\Users\D\.minimax\scratch')
foreach($r in $roots){
  Get-ChildItem -LiteralPath $r -Recurse -File -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Extension -in @('.zip','.7z','.rar','.tar','.gz','.iso','.exe','.msi') -and $_.Length -gt 50MB } |
    ForEach-Object { '{0,10:N1} MB | {1}' -f ($_.Length/1MB), $_.FullName }
}
Write-Output ""
Write-Output "=== IMAGES >= 10MB (evidence/screenshot/media) ==="
foreach($r in $roots){
  Get-ChildItem -LiteralPath $r -Recurse -File -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Extension -in @('.png','.jpg','.jpeg','.webp','.gif','.mp4','.mov','.webm','.psd','.svg','.json') -and $_.Length -gt 10MB } |
    ForEach-Object { '{0,10:N1} MB | {1}' -f ($_.Length/1MB), $_.FullName }
}
Write-Output 'DONE'
