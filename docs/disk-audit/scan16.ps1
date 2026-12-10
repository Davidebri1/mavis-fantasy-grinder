
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
Write-Output "=== live-growth delta candidates (compare to earlier readings) ==="
$pairs = @(
 @('C:\Users\D\AppData\Local\Temp', 1961),
 @('C:\Users\D\Documents\collider_flutter_ARGON_8474\build', 435),
 @('C:\Users\D\Documents\collider_flutter_ARGON_8474\.dart_tool', 779),
 @('C:\Users\D\Documents\collider_flutter_ARGON_8474\.worktrees', 1903),
 @('C:\Users\D\Documents\collider_flutter_ARGON_8474\dev', 601),
 @('C:\Users\D\.minimax\v2', 4883),
 @('C:\Users\D\.minimax\scratch', 2102),
 @('C:\Users\D\.cache', 167),
 @('C:\Users\D\.codex', 609),
 @('C:\Users\D\Documents\Codex', 12523)
)
foreach($p in $pairs){
  $now = (Get-DirSize $p[0])/1MB
  '{0,12:N1} MB now (was {1,8:N1} MB) delta {2,+9:N1} MB | {3}' -f $now, $p[1], ($now-$p[1]), $p[0]
}
Write-Output ""
Write-Output "=== ARGON_8474 build/ internals now ==="
Get-ChildItem 'C:\Users\D\Documents\collider_flutter_ARGON_8474\build' -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
Write-Output ""
Write-Output "=== .worktrees now ==="
Get-ChildItem 'C:\Users\D\Documents\collider_flutter_ARGON_8474\.worktrees' -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
Write-Output ""
Write-Output "=== Temp: biggest children ==="
Get-ChildItem 'C:\Users\D\AppData\Local\Temp' -Force -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 12 | ForEach-Object {
  if($_.PSIsContainer){ '{0,12:N1} MB | {1:HH:mm} | {2}' -f ((Get-DirSize $_.FullName)/1MB), $_.LastWriteTime, $_.FullName }
  else { '{0,12:N1} MB | {1:HH:mm} | {2} (file)' -f ($_.Length/1MB), $_.LastWriteTime, $_.FullName } }
