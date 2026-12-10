
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
Write-Output "=== H: and P: drives ==="
foreach($d in @('H:\','P:\')){
  Write-Output "-- $d"
  Get-ChildItem -LiteralPath $d -Force -ErrorAction SilentlyContinue | Select-Object -First 12 | ForEach-Object {
    if($_.PSIsContainer){ '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
    else { '{0,12:N1} MB | {1} (file)' -f ($_.Length/1MB), $_.FullName } }
}
Write-Output ""
Write-Output "=== RE-VERIFY key numbers (post-scan) ==="
$check = @(
 'C:\Program Files (x86)\Diablo IV',
 'C:\Users\D\AppData\Local\uv\cache',
 'C:\Users\D\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\vm_bundles',
 'C:\Users\D\AppData\Local\Google\Chrome\User Data',
 'C:\Users\D\.local\share\opencode\worktree',
 'C:\Users\D\Documents\Codex\2026-12-09\pets-plugin-work-pets-openai-curated-5',
 'C:\Users\D\Documents\collider aggregated projects eval\mavis-flow-curate',
 'C:\Users\D\Documents\collider_flutter_ARGON_8474',
 'C:\Users\D\Documents\collider_flutter_ARGON_8474\build\web',
 'C:\Users\D\Documents\collider_flutter_ARGON_8474\.dart_tool',
 'C:\Users\D\Documents\collider_flutter_ARGON_8474\.git',
 'C:\Users\D\AppData\Local\Temp',
 'C:\Users\D\AppData\Local\.dartServer',
 'C:\$Recycle.Bin'
)
foreach($c in $check){ '{0,12:N1} MB | {1}' -f ((Get-DirSize $c)/1MB), $c }
Write-Output ""
Write-Output "=== opencode DB backups on F: ==="
Get-ChildItem 'F:\' -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in @('.db','.db-wal','.db-shm') } | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ($_.Length/1MB), $_.FullName }
Write-Output ""
Write-Output "=== mavis-flow-curate: are raw/out/loop-clean identical? file counts ==="
foreach($d in @('raw','out','loop-clean','loop-clean2','loop-final','cyclic')){
  $p = 'C:\Users\D\Documents\collider aggregated projects eval\mavis-flow-curate\' + $d
  if(Test-Path $p){
    $fs = Get-ChildItem $p -File -Recurse -Force -ErrorAction SilentlyContinue
    '{0,-12} files={1,4}  bytes={2,12:N1} MB' -f $d, $fs.Count, ((($fs | Measure-Object Length -Sum).Sum)/1MB) } }
Write-Output 'DONE'
