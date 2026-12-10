$ErrorActionPreference='Stop'
$pairs = @()
function Add-Pair($repo,$old,$new,$label){ $script:pairs += [pscustomobject]@{repo=$repo;old=$old;new=$new;label=$label} }

$mimo = 'C:\Users\D\Documents\collider-source-Mimo'
Add-Pair $mimo '3216630' '70a8c4a' 'mimo-scrub'
Add-Pair $mimo '70a8c4a' 'e90fa14e' 'mimo-memex-dropin'

$argon = 'C:\Users\D\Documents\collider_flutter_ARGON_8474'
$argonMap = Get-Content -Raw 'C:\Users\D\mavis-outlier\tools\mavis-argon-map.json' | ConvertFrom-Json
foreach ($prop in $argonMap.PSObject.Properties) {
  $b = $prop.Name; $new = $prop.Value
  $oldRef = "closeout/20261210-pre-secret-scrub-" + ($b -replace '/','-')
  $old = git -C $argon rev-parse $oldRef 2>$null
  if ($old) { Add-Pair $argon $old $new ("argon-" + $b) }
}

$a6420 = 'C:\Users\D\Documents\collider_flutter_ARGON_6420'
Add-Pair $a6420 '1c0dd09' '94e457bc' 'argon6420-memex'

$mo = 'C:\Users\D\mavis-outlier'
$chain = Get-Content -Raw 'C:\Users\D\mavis-outlier\tools\mavis-chain3-map.json' | ConvertFrom-Json
foreach ($prop in $chain.PSObject.Properties) {
  if ($prop.Name -ne $prop.Value) { Add-Pair $mo $prop.Name $prop.Value ("chain3-" + $prop.Name.Substring(0,7)) }
}

$dfsRepo = 'C:\Users\D\DFS Github'
$dfsMap = Get-Content -Raw 'C:\Users\D\mavis-outlier\tools\mavis-dfs-map.json' | ConvertFrom-Json
foreach ($prop in $dfsMap.PSObject.Properties) {
  $old = git -C $dfsRepo rev-parse $prop.Name 2>$null
  if ($old) { Add-Pair $dfsRepo $old $prop.Value ("dfs-" + $prop.Name) }
}

$pairs | ConvertTo-Json -Depth 4 | Set-Content -Path 'C:\Users\D\mavis-outlier\tools\mavis-enc-pairs.json' -Encoding UTF8
Write-Output ("pairs=" + $pairs.Count)
$pairs | ForEach-Object { Write-Output ($_.label + " :: " + $_.repo + " :: " + $_.old.Substring(0,8) + " -> " + $_.new.Substring(0,8)) }
