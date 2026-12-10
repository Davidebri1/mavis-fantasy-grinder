
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
Write-Output "=== C: ROOT DIRECTORIES ==="
$rootkids = Get-ChildItem -LiteralPath 'C:\' -Directory -Force -ErrorAction SilentlyContinue
$jobs=@()
foreach($k in $rootkids){
  $jobs += Start-Job -ScriptBlock { param($p,$Dest)
    $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
    $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
    [pscustomobject]@{P=$p;B=$b} } -ArgumentList $k.FullName,$Dest
}
$jobs | Wait-Job | Receive-Job | Sort-Object B -Descending | ForEach-Object { '{0,14:N1} MB | {1}' -f ($_.B/1MB), $_.P }
$jobs | Remove-Job -Force
Write-Output ""
Write-Output "=== BUILD ARTIFACTS under C:\Users\D\Documents (depth<=5) ==="
$art = Get-ChildItem -LiteralPath 'C:\Users\D\Documents' -Directory -Recurse -Depth 5 -Force -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -in @('build','.dart_tool','node_modules','.pub-cache','build_web','web') }
$jobs=@()
foreach($a in $art){
  $jobs += Start-Job -ScriptBlock { param($p,$Dest)
    $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
    $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
    [pscustomobject]@{P=$p;B=$b} } -ArgumentList $a.FullName,$Dest
}
$jobs | Wait-Job | Receive-Job | Sort-Object B -Descending | Select-Object -First 60 | ForEach-Object { '{0,14:N1} MB | {1}' -f ($_.B/1MB), $_.P }
$jobs | Remove-Job -Force
Write-Output 'DONE'
