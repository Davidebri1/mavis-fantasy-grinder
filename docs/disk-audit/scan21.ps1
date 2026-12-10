
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
Write-Output "=== root dirs now (was: Users 255001 / PF86 173378 / Windows 34542 / PF 10158 / PD 3138 / Recycle 2661) ==="
$rootkids = Get-ChildItem -LiteralPath 'C:\' -Directory -Force -ErrorAction SilentlyContinue
$jobs=@()
foreach($k in $rootkids){
  $jobs += Start-Job -ScriptBlock { param($p,$Dest)
    $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
    $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
    [pscustomobject]@{P=$p;B=$b} } -ArgumentList $k.FullName,$Dest
}
$res = $jobs | Wait-Job | Receive-Job; $jobs | Remove-Job -Force
$res | Sort-Object B -Descending | Select-Object -First 8 | ForEach-Object { '{0,12:N1} MB | {1}' -f ($_.B/1MB), $_.P }
Write-Output ""
Write-Output "=== pagefile / swapfile / hiberfil actual sizes ==="
Get-ChildItem 'C:\' -Force -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'pagefile|swapfile|hiberfil' } | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ($_.Length/1MB), $_.FullName }
Write-Output ""
Write-Output "=== System Volume Information (restore points / shadow copies) ==="
vssadmin list shadowstorage 2>&1 | Select-Object -First 20
Write-Output ""
Write-Output "=== free space now ==="
'{0:N2} GB free' -f ((Get-PSDrive C).Free/1GB)
