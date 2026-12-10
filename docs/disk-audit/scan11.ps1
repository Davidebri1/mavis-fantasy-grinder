
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
$roots = @('C:\Users\D\Documents','C:\Users\D\mavis-outlier','C:\Users\D\Desktop','C:\Users\D\.minimax\scratch')
$all = @()
foreach($r in $roots){
  $all += Get-ChildItem -LiteralPath $r -Directory -Recurse -Depth 7 -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -eq 'web' -and $_.Parent.Name -eq 'build' } | Select-Object -ExpandProperty FullName
}
$jobs=@()
foreach($a in $all){
  $jobs += Start-Job -ScriptBlock { param($p,$Dest)
    $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
    $b=-1;$n=0; foreach($l in $o){ if($l -match 'Files\s*:\s*([0-9]+)'){ $n=[int64]$Matches[1] }
      if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1] } }
    [pscustomobject]@{P=$p;B=$b;N=$n} } -ArgumentList $a,$Dest
}
$res = $jobs | Wait-Job | Receive-Job
$jobs | Remove-Job -Force
'build/web dirs: {0}' -f $res.Count
'TOTAL build/web bytes: {0:N1} MB   files: {1}' -f ((($res | Measure-Object B -Sum).Sum)/1MB), (($res | Measure-Object N -Sum).Sum)
'median per build/web: {0:N1} MB' -f (($res | Sort-Object B | Select-Object -Index ([int]($res.Count/2))).B/1MB)
'min: {0:N1} MB  max: {1:N1} MB' -f (($res | Measure-Object B -Minimum).Minimum/1MB), (($res | Measure-Object B -Maximum).Maximum/1MB)
Write-Output ""
Write-Output "=== .mavis-review tree ==="
Get-ChildItem -LiteralPath 'C:\Users\D\Documents\.mavis-review' -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
Write-Output ""
Write-Output "=== Documents 01_Active_Projects + codex other days ==="
foreach($p in @('C:\Users\D\Documents\01_Active_Projects','C:\Users\D\Documents\Codex\2026-12-07')){
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $p)/1MB), $p }
Write-Output 'DONE'
