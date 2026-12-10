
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
  $kids = Get-ChildItem -LiteralPath $par -Directory -Force -ErrorAction SilentlyContinue
  $jobs = @()
  foreach($k in $kids){
    $jobs += Start-Job -ScriptBlock {
      param($p,$Dest)
      $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
      $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
      [pscustomobject]@{P=$p;B=$b}
    } -ArgumentList $k.FullName,$Dest
  }
  $res = $jobs | Wait-Job | Receive-Job
  $jobs | Remove-Job -Force
  $res | Sort-Object B -Descending | Select-Object -First $top | ForEach-Object { '{0,14:N1} MB | {1}' -f ($_.B/1MB), $_.P }
  Write-Output ""
}
Kids 'C:\Users\D\AppData\Local\uv' 8
Kids 'C:\Users\D\AppData\Local\Google' 8
Kids 'C:\Users\D\AppData\Local\Claude-Data' 8
Kids 'C:\Users\D\.local\share' 10
Kids 'C:\Users\D\.minimax\v2' 10
Kids 'C:\Users\D\.minimax\scratch' 10
Kids 'C:\Users\D\Documents\Codex' 10
Kids 'C:\Users\D\Documents\collider aggregated projects eval' 10
Write-Output 'DONE'
