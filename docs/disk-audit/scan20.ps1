
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
$pairs = @(
 'C:\Users\D\AppData\Local|96940',
 'C:\Users\D\AppData\Roaming|11890',
 'C:\Users\D\Documents|64044',
 'C:\Users\D\.minimax|7598',
 'C:\Users\D\.local|8758',
 'C:\Users\D\.gemini|22763',
 'C:\Users\D\.codex|609',
 'C:\Users\D\AppData\Local\Google|11715',
 'C:\Users\D\AppData\Local\Temp|1961',
 'C:\Users\D\.minimax\v2\sessions|2337',
 'C:\Users\D\.minimax\v2\sqlite|1217',
 'C:\Users\D\.minimax\v2\assets|630',
 'C:\Users\D\AppData\Local\.dartServer|2002',
 'C:\Users\D\AppData\Local\hermes|2949',
 'C:\Users\D\AppData\Local\Claude-Data|10557'
)
foreach($s in $pairs){
  $parts = $s -split '\|'
  $now = (Get-DirSize $parts[0])/1MB
  $was = [double]$parts[1]
  $delta = $now - $was
  Write-Output ($parts[0] + ' | now=' + [math]::Round($now,1) + ' MB | was=' + [math]::Round($was,1) + ' MB | delta=' + [math]::Round($delta,1) + ' MB')
}
