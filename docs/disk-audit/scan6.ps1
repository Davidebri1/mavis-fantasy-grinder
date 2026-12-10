
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
Write-Output "=== ALL build\web dirs (the deployable web output) ==="
$webs = Get-ChildItem -LiteralPath 'C:\Users\D\Documents' -Directory -Recurse -Depth 6 -Force -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -eq 'web' -and $_.Parent.Name -eq 'build' }
$jobs=@()
foreach($a in $webs){
  $jobs += Start-Job -ScriptBlock { param($p,$Dest)
    $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
    $b=-1; $n=-1; foreach($l in $o){ if($l -match 'Files\s*:\s*([0-9]+)'){ $n=[int64]$Matches[1] }
      if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1] } }
    [pscustomobject]@{P=$p;B=$b;N=$n} } -ArgumentList $a.FullName,$Dest
}
$res = $jobs | Wait-Job | Receive-Job
$jobs | Remove-Job -Force
$res | Sort-Object B -Descending | Select-Object -First 25 | ForEach-Object { '{0,10:N1} MB | {1,6} files | {2}' -f ($_.B/1MB), $_.N, $_.P }
Write-Output ""
Write-Output "=== mavis-outlier breakdown ==="
Get-ChildItem -LiteralPath 'C:\Users\D\mavis-outlier' -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
Write-Output ""
Write-Output "=== .minimax\scratch\repos ==="
Get-ChildItem -LiteralPath 'C:\Users\D\.minimax\scratch\repos' -Directory -Force -ErrorAction SilentlyContinue | Select-Object -First 15 | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
Write-Output ""
Write-Output "=== .worktrees dirs under Documents collider trees ==="
Get-ChildItem -LiteralPath 'C:\Users\D\Documents' -Directory -Recurse -Depth 3 -Force -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -eq '.worktrees' } | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
Write-Output 'DONE'
