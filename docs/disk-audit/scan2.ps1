
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
$parents = @(
 'C:\Users\D\AppData\Local',
 'C:\Users\D\AppData\Roaming',
 'C:\Users\D\Documents',
 'C:\Users\D\.local',
 'C:\Users\D\.minimax',
 'C:\Users\D\Downloads',
 'C:\Users\D\Pictures',
 'C:\Users\D\Desktop'
)
foreach($par in $parents){
  Write-Output "### $par"
  $kids = Get-ChildItem -LiteralPath $par -Directory -Force -ErrorAction SilentlyContinue
  $jobs = @()
  foreach($k in $kids){
    $jobs += Start-Job -ScriptBlock {
      param($p,$Dest)
      $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
      $b = -1
      foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
      [pscustomobject]@{P=$p;B=$b}
    } -ArgumentList $k.FullName,$Dest
  }
  $res = $jobs | Wait-Job | Receive-Job
  $jobs | Remove-Job -Force
  $res | Sort-Object B -Descending | Select-Object -First 14 | ForEach-Object { '{0,14:N1} MB | {1}' -f ($_.B/1MB), $_.P }
  Write-Output ""
}
Write-Output 'DONE'
