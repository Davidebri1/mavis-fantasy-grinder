
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
function Kids($par,$top,$label){
  Write-Output "### $par"
  $kids = Get-ChildItem -LiteralPath $par -Directory -Force -ErrorAction SilentlyContinue
  $jobs=@()
  foreach($k in $kids){
    $jobs += Start-Job -ScriptBlock { param($p,$Dest)
      $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
      $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
      [pscustomobject]@{P=$p;B=$b} } -ArgumentList $k.FullName,$Dest
  }
  $res = $jobs | Wait-Job | Receive-Job
  $jobs | Remove-Job -Force
  $res | Sort-Object B -Descending | Select-Object -First $top | ForEach-Object { '{0,14:N1} MB | {1}' -f ($_.B/1MB), $_.P }
  Write-Output ""
}
Kids 'C:\Program Files (x86)' 12 'pf86'
Kids 'C:\Users\D\Documents\Codex\2026-12-09' 12 'codex1209'
Kids 'C:\Users\D\AppData\Local\uv\cache' 8 'uvcache'
Kids 'C:\Users\D\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc' 8 'claude'
Kids 'C:\Users\D\.local\share\opencode' 8 'opencode'
Kids 'C:\Users\D\Documents\collider aggregated projects eval\mavis-flow-curate' 8 'flowcurate'
Kids 'C:\Users\D\AppData\Local\Google\Chrome' 8 'chrome'
Write-Output 'DONE'
