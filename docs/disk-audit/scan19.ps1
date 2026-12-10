
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
$cmp = @(
 [pscustomobject]@{P='C:\Users\D\AppData\Local'; Was=96940},
 [pscustomobject]@{P='C:\Users\D\AppData\Roaming'; Was=11890},
 [pscustomobject]@{P='C:\Users\D\Documents'; Was=64044},
 [pscustomobject]@{P='C:\Users\D\.minimax'; Was=7598},
 [pscustomobject]@{P='C:\Users\D\.local'; Was=8758},
 [pscustomobject]@{P='C:\Users\D\.gemini'; Was=22763},
 [pscustomobject]@{P='C:\Users\D\.codex'; Was=609},
 [pscustomobject]@{P='C:\Users\D\AppData\Local\Google'; Was=11715},
 [pscustomobject]@{P='C:\Users\D\AppData\Local\Temp'; Was=1961},
 [pscustomobject]@{P='C:\Users\D\.minimax\v2\sessions'; Was=2337},
 [pscustomobject]@{P='C:\Users\D\.minimax\v2\sqlite'; Was=1217},
 [pscustomobject]@{P='C:\Users\D\.minimax\v2\assets'; Was=630},
 [pscustomobject]@{P='C:\Users\D\AppData\Local\.dartServer'; Was=2002}
)
foreach($c in $cmp){
  $now = (Get-DirSize $c.P)/1MB
  Write-Output ('{0,10:N1} MB now | was {1,9:N1} | delta {2,+9:N1} MB | {3}' -f $now, $c.Was, ($now-$c.Was), $c.P)
}
