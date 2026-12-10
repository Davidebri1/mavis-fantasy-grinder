$ErrorActionPreference='Continue'
function RG([string]$repo, [string[]]$argv) {
  $out = & git -C $repo @argv 2>&1
  return ($out | Out-String).Trim()
}
$path = 'third_party/memex/lib/data/services/gemini_auth_service.dart'
$good = 'a779ee77dab35bb80eb6e2413727d12420def01e'
$bad  = '82de620bda385a89a19d9795feb6421a6bbeb0af'

# --- fix ARGON_6420 index (worktree left alone) ---
$a = 'C:\Users\D\Documents\collider_flutter_ARGON_6420'
Write-Output ('ARGON6420 reset index: ' + (RG $a @('reset','--quiet')))
Write-Output ('ARGON6420 status:')
Write-Output (RG $a @('status','--porcelain=v1'))
Write-Output ('ARGON6420 HEAD blob: ' + (RG $a @('rev-parse',('HEAD:' + $path))))
Write-Output ('ARGON6420 remote tip: ' + (RG $a @('rev-parse','origin/feature/mavis-memex-dropin')))

# --- repair every collider-source branch carrying the byte-dump blob ---
$m = 'C:\Users\D\Documents\collider-source-Mimo'
RG $m @('fetch','origin','--prune') | Out-Null
$branches = New-Object System.Collections.ArrayList
$names = RG $m @('for-each-ref','--format=%(refname:short)','refs/remotes/origin')
foreach ($raw in ($names -split "`r?`n")) {
  $b = $raw.Trim()
  if (-not $b) { continue }
  if ($b -eq 'origin/HEAD') { continue }
  $spec = ($b + ':' + $path)
  $blob = RG $m @('rev-parse',$spec)
  if ($blob -eq $bad) { [void]$branches.Add($b) }
}
Write-Output ('branches with byte-dump blob: ' + $branches.Count)
$msgFile = 'C:\Users\D\mavis-outlier\tools\_msg_repair.txt'
$report = @()
foreach ($b in $branches) {
  $name = $b -replace '^origin/',''
  $tip = (RG $m @('rev-parse',$b)).Trim()
  $idx = Join-Path $env:TEMP ('mavis_idx_' + [System.Guid]::NewGuid().ToString('N'))
  $env:GIT_INDEX_FILE = $idx
  RG $m @('read-tree',$tip) | Out-Null
  RG $m @('update-index','--add','--cacheinfo',('100644,' + $good + ',' + $path)) | Out-Null
  $tree = (RG $m @('write-tree')).Trim()
  $c = (RG $m @('commit-tree',$tree,'-p',$tip,'-F',$msgFile)).Trim()
  Remove-Item $idx -Force -ErrorAction SilentlyContinue
  $env:GIT_INDEX_FILE = $null
  $p = RG $m @('push','origin',($c + ':refs/heads/' + $name))
  $flat = ($p -replace "`r?`n",' ')
  $status = if ($flat -match '->') { 'PUSHED' } else { 'FAILED' }
  $report += ($name + ' | ' + $tip.Substring(0,8) + ' -> ' + $c.Substring(0,8) + ' | ' + $status + $(if ($status -eq 'FAILED') { ' :: ' + $flat.Substring(0,[Math]::Min(300,$flat.Length)) } else { '' }))
}
$report | ForEach-Object { Write-Output $_ }
