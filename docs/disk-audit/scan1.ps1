
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
$targets = @(
 'C:\Users\D\Documents','C:\Users\D\mavis-outlier','C:\Users\D\AppData\Local',
 'C:\Users\D\AppData\Roaming','C:\Users\D\AppData\LocalLow','C:\Users\D\Downloads',
 'C:\Users\D\Pictures','C:\Users\D\Desktop','C:\Users\D\Videos','C:\Users\D\OneDrive',
 'C:\Users\D\.cache','C:\Users\D\.ollama','C:\Users\D\.gradle','C:\Users\D\.m2',
 'C:\Users\D\npm-cache','C:\Users\D\node_modules','C:\Users\D\flutter','C:\Users\D\.wrangler',
 'C:\Users\D\.vscode','C:\Users\D\.cursor','C:\Users\D\.claude','C:\Users\D\.codex',
 'C:\Users\D\.docker','C:\Users\D\antigravity','C:\Users\D\ANTIGRAV TESTING COLLIDER',
 'C:\Users\D\collider web lov','C:\Users\D\coolider web lov','C:\Users\D\collider_vision',
 'C:\Users\D\mavis-flow-assets','C:\Users\D\mavis-flow-cdp',
 'C:\Users\D\Google_Drive_DFS_Optimizer','C:\Users\D\Google_Drive_Nexus_Inventions',
 'C:\Users\D\.minimax','C:\Users\D\.minimax-agent','C:\Users\D\.minimax-skills',
 'C:\Users\D\.minimax-computer-use','C:\workspace','C:\ProgramData','C:\TEMP','C:\tmp',
 'C:\Users\D\blobs','C:\Users\D\src','C:\Users\D\Apps','C:\Users\D\DFS Github',
 'C:\Users\D\Lovable Revs','C:\Users\D\terminals','C:\Users\D\WIP','C:\Users\D\.multi',
 'C:\Users\D\.reasonix','C:\Users\D\.zenflow','C:\Users\D\.serena','C:\Users\D\.supabase',
 'C:\Users\D\basic-memory','C:\Users\D\.antigravity-ide','C:\Users\D\.basic-memory',
 'C:\Users\D\.jazz','C:\Users\D\.rovodev','C:\Users\D\.moxby','C:\Users\D\.netlify',
 'C:\Users\D\.rork','C:\Users\D\.kilocode','C:\Users\D\.sherlock','C:\Users\D\.factory',
 'C:\Users\D\.continue','C:\Users\D\.cline','C:\Users\D\.roo','C:\Users\D\.augment',
 'C:\Users\D\.expo','C:\Users\D\.bun','C:\Users\D\.local','C:\Users\D\.cache',
 'C:\Users\D\.kiro','C:\Users\D\.kimi-code','C:\Users\D\.trae','C:\Users\D\.trae-cn',
 'C:\Users\D\.openclaw','C:\Users\D\.openhands','C:\Users\D\.openchamber','C:\Users\D\.grok',
 'C:\Users\D\.grokbot','C:\Users\D\.iflow','C:\Users\D\.impeccable','C:\Users\D\.kode'
)
foreach($t in $targets){ $b = Get-DirSize $t; '{0}|{1}' -f $b,$t }
Write-Output 'DONE'
