
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
Write-Output "=== F: top level sizes ==="
Get-ChildItem -LiteralPath 'F:\' -Force -ErrorAction SilentlyContinue | Where-Object { $_.PSIsContainer } | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
Write-Output ""
Write-Output "=== .git dirs under Documents (source-of-truth repos) ==="
Get-ChildItem -LiteralPath 'C:\Users\D\Documents' -Directory -Recurse -Depth 3 -Force -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -eq '.git' } | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.Parent.FullName }
Write-Output ""
Write-Output "=== ONE Collider tree: source vs artifacts ==="
$t='C:\Users\D\Documents\collider_flutter_ARGON_8474'
'{0,12:N1} MB | TOTAL {1}' -f ((Get-DirSize $t)/1MB), $t
foreach($sub in @('build','.dart_tool','node_modules','.git','assets','dev','.worktrees','data','docs','test','android','ios','web','lib')){
  $p = Join-Path $t $sub
  if(Test-Path -LiteralPath $p){ '{0,12:N1} MB | {1}' -f ((Get-DirSize $p)/1MB), $p }
}
Write-Output ""
Write-Output "=== build/web file count and top files (ARGON_8474) ==="
Get-ChildItem -LiteralPath 'C:\Users\D\Documents\collider_flutter_ARGON_8474\build\web' -File -Recurse -Force -ErrorAction SilentlyContinue |
  Sort-Object Length -Descending | Select-Object -First 12 | ForEach-Object {
  '{0,10:N1} MB | {1}' -f ($_.Length/1MB), $_.FullName.Replace('C:\Users\D\Documents\collider_flutter_ARGON_8474\build\web\','') }
Write-Output 'DONE'
