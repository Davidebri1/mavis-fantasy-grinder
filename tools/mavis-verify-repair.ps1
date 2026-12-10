$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\Documents\collider-source-Mimo'
$path='third_party/memex/lib/data/services/gemini_auth_service.dart'
$good='a779ee77dab35bb80eb6e2413727d12420def01e'
$bad='82de620bda385a89a19d9795feb6421a6bbeb0af'
RG $m @('fetch','origin','--prune') | Out-Null
Write-Output '--- verify all remote branches now ---'
$names = RG $m @('for-each-ref','--format=%(refname:short)','refs/remotes/origin')
foreach ($raw in ($names -split "`r?`n")) {
  $b=$raw.Trim(); if (-not $b -or $b -eq 'origin/HEAD') { continue }
  $blob = RG $m @('rev-parse',($b + ':' + $path))
  if (-not $blob) { continue }
  $tag = if ($blob -eq $good) {'GOOD'} elseif ($blob -eq $bad) {'BYTE-DUMP'} else {'other'}
  if ($tag -ne 'GOOD') { Write-Output ($b + ' -> ' + $tag + ' ' + $blob) }
}
Write-Output '--- done listing non-good ---'
Write-Output ('origin/main blob: ' + (RG $m @('rev-parse',('origin/main:' + $path))))
Write-Output ('origin/main sha: ' + (RG $m @('rev-parse','origin/main')))
