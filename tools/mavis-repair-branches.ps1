$ErrorActionPreference='Continue'
function RG([string]$repo, [string[]]$argv) {
  $out = & git -C $repo @argv 2>&1
  return ($out | Out-String).Trim()
}
$path = 'third_party/memex/lib/data/services/gemini_auth_service.dart'
$good = 'a779ee77dab35bb80eb6e2413727d12420def01e'
$bad  = '82de620bda385a89a19d9795feb6421a6bbeb0af'
$nl = [string][char]10

$msgRepair = 'closeout 2026-12-10: restore the Gemini OAuth service source in third_party/memex' + $nl + $nl +
'The committed copy of this file had been written as a decimal byte dump (one line per byte value),' + $nl +
'so the Dart source was unreadable. This restores the real service file. The OAuth client secret is still' + $nl +
'not carried in the repo: supply it at build time with --dart-define=GEMINI_OAUTH_CLIENT_SECRET.'
$msgFile = 'C:\Users\D\mavis-outlier\tools\_msg_repair.txt'
Set-Content -Path $msgFile -Value $msgRepair -Encoding UTF8

function New-RepairCommit($repo, $parent) {
  $idx = Join-Path $env:TEMP ('mavis_idx_' + [System.Guid]::NewGuid().ToString('N'))
  $env:GIT_INDEX_FILE = $idx
  RG $repo @('read-tree', $parent) | Out-Null
  RG $repo @('update-index','--add','--cacheinfo','100644,' + $good + ',' + $path) | Out-Null
  $tree = RG $repo @('write-tree')
  $c = RG $repo @('commit-tree', $tree, '-p', $parent, '-F', $msgFile)
  Remove-Item $idx -Force -ErrorAction SilentlyContinue
  $env:GIT_INDEX_FILE = $null
  return $c
}

# ---------------- ARGON 6420 ----------------
$a = 'C:\Users\D\Documents\collider_flutter_ARGON_6420'
$X = (RG $a @('rev-parse','origin/feature/mavis-memex-dropin')).Trim()
Write-Output ("ARGON6420 published tip X = " + $X)
Write-Output ("  X auth blob = " + (RG $a @('rev-parse', $X + ':' + $path)))
$oldHead = (RG $a @('rev-parse','HEAD')).Trim()
Write-Output ("  local HEAD = " + $oldHead)
RG $a @('branch','closeout/20261210-pre-credential-scrub-feature-mavis-memex-dropin', $oldHead) | Out-Null
$newc = New-RepairCommit $a $X
Write-Output ("  new repair commit = " + $newc)
RG $a @('update-ref','refs/heads/feature/mavis-memex-dropin', $newc, $oldHead) | Out-Null
# restore credential-bearing files to the published tip's content
$files = @('dev/online_test/data/collider_config.json','dev/online_test/data_agents/collider_config.json','dev/online_test/data_cfg/collider_config.json','dev/online_test/data_real/collider_config.json','tools/collider_config.py','web/configurator.html')
RG $a @('checkout','HEAD','--') + $files | Out-Null
Write-Output ("  status after: " + (RG $a @('status','--porcelain=v1')))
Write-Output ("  push: " + (RG $a @('push','origin','feature/mavis-memex-dropin')))

# ---------------- collider-source: repair every branch carrying the byte-dump blob ----------------
$m = 'C:\Users\D\Documents\collider-source-Mimo'
RG $m @('fetch','origin','--prune') | Out-Null
$branches = @()
RG $m @('for-each-ref','--format=%(refname:short)','refs/remotes/origin') | ForEach-Object {
  $b = $_.Trim()
  if ($b -eq 'origin/HEAD') { return }
  $blob = (RG $m @('rev-parse', $b + ':' + $path)).Trim()
  if ($blob -eq $bad) { $branches += $b }
}
Write-Output ("branches carrying the byte-dump blob: " + $branches.Count)
$report = @()
foreach ($b in $branches) {
  $name = $b -replace '^origin/',''
  $tip = (RG $m @('rev-parse', $b)).Trim()
  $c = New-RepairCommit $m $tip
  $p = RG $m @('push','origin', ($c + ':refs/heads/' + $name))
  $ok = $p -match 'To https://github.com' -or $p -match '->'
  $report += ($name + ' | ' + $tip.Substring(0,8) + ' -> ' + $c.Substring(0,8) + ' | ' + $(if ($ok) {'PUSHED'} else {'FAILED: ' + ($p -replace "`r?`n",' ')}))
}
$report | ForEach-Object { Write-Output $_ }
