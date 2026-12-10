$ErrorActionPreference='Stop'
$tools = 'C:\Users\D\mavis-outlier\tools'
$docs  = 'C:\Users\D\mavis-outlier\docs'

$scope   = Get-Content -Raw "$tools\mavis-scope.json" | ConvertFrom-Json
$audit   = Get-Content -Raw "$tools\mavis-audit-state.json" | ConvertFrom-Json
$sweep   = @{}; Get-Content "$tools\mavis-sweep-results.jsonl" | ForEach-Object { $o = $_ | ConvertFrom-Json; $sweep[$o.repo] = $o }
$fcommit = @{}; Get-Content "$tools\mavis-final-commit.jsonl" | ForEach-Object { $o = $_ | ConvertFrom-Json; $fcommit[$o.repo] = $o }
$fpush   = @{}; Get-Content "$tools\mavis-final-push.jsonl" | ForEach-Object { $o = $_ | ConvertFrom-Json; $fpush[$o.repo] = $o }
$mrg     = @{}; Get-Content "$tools\mavis-merge-results.jsonl" | ForEach-Object { $o = $_ | ConvertFrom-Json; $mrg[$o.repo] = $o }

# per-repo audit rows
$byRepo = @{}
foreach ($row in $audit) {
  if (-not $byRepo.ContainsKey($row.repo)) { $byRepo[$row.repo] = New-Object System.Collections.ArrayList }
  [void]$byRepo[$row.repo].Add($row)
}

$stateText = @{
  'pushed-in-sync'                    = 'pushed, in sync with remote'
  'local-branch-exists-on-remote'     = 'branch name exists on remote'
  'pushed-remote-ahead'               = 'remote ahead of local tip'
  'no-upstream'                       = 'not on any remote'
  'local-ahead-remote'                = 'local ahead of remote tip'
  'remote-url'                        = 'remote'
}

$csv = New-Object System.Collections.ArrayList
$repoSummaries = New-Object System.Collections.ArrayList
$totCommits = 0; $totFiles = 0; $totRestored = 0; $totDeleted = 0; $totPushed = 0; $totMerged = 0; $totConflict = 0; $totHeld = 0

foreach ($s in $scope) {
  $repo = $s.path
  $name = Split-Path $repo -Leaf
  $rows = if ($byRepo.ContainsKey($repo)) { $byRepo[$repo] } else { @() }
  $remote = ''
  foreach ($r in $rows) { if ($r.state -eq 'remote-url') { $remote = $r.detail } }
  if (-not $remote) {
    $rv = (git -C $repo remote -v 2>$null | Out-String).Trim()
    if ($rv) { $remote = (($rv -split "`r?`n")[0] -split '\s+' | Select-Object -First 2) -join ' ' }
  }

  # commits
  $commitLines = New-Object System.Collections.ArrayList
  $nCommits = 0; $nFiles = 0
  if ($sweep.ContainsKey($repo)) {
    foreach ($c in $sweep[$repo].commits) {
      [void]$commitLines.Add(($c.branch + ' @ ' + $c.sha + ' - ' + $c.files + ' files (' + $c.top + ')'))
      $nCommits++; $nFiles += [int]$c.files
    }
  }
  if ($fcommit.ContainsKey($repo)) {
    foreach ($c in $fcommit[$repo].commits) {
      if ($c.branch) {
        [void]$commitLines.Add(($c.branch + ' @ ' + $c.sha + ' - ' + $c.files + ' files (' + $c.top + ')'))
        $nCommits++; $nFiles += [int]$c.files
      }
    }
  }
  $restored = 0; $deleted = 0; $held = @()
  if ($sweep.ContainsKey($repo)) {
    $restored = @($sweep[$repo].restored).Count
    $deleted = @($sweep[$repo].deletedRecorded).Count
    $held = @($sweep[$repo].held)
  }
  if ($fcommit.ContainsKey($repo)) { $held = @($held) + @($fcommit[$repo].held) }

  # merges
  $mergedBranches = @(); $conflictBranches = @(); $blockedDefault = $false
  if ($mrg.ContainsKey($repo)) {
    foreach ($m in $mrg[$repo].merges) {
      if ($m.result -eq 'merged') { $mergedBranches += $m.branch }
      elseif ($m.result -match 'NOT merged') { $conflictBranches += $m.branch }
      elseif ($m.result -match 'remote default not merged in') { $blockedDefault = $true }
    }
  }

  # pushes
  $pushedBranches = @(); $skipped = @()
  if ($fpush.ContainsKey($repo)) {
    foreach ($p in $fpush[$repo].pushed) { $pushedBranches += $p.branch }
    foreach ($p in $fpush[$repo].skipped) { $skipped += ($p.branch + ' (' + $p.why + ')') }
  }
  if (-not $remote) { $pushedBranches = @() }

  $totCommits += $nCommits; $totFiles += $nFiles; $totRestored += $restored; $totDeleted += $deleted
  $totMerged += $mergedBranches.Count; $totConflict += $conflictBranches.Count; $totHeld += $held.Count

  # branch rows
  foreach ($r in $rows) {
    if ($r.state -eq 'remote-url') { continue }
    $st = $stateText[$r.state]
    if (-not $st) { $st = $r.state }
    $branch = $r.branch
    $what = ($commitLines | Where-Object { $_ -like ($branch + ' *') }) -join ' ; '
    if (-not $what) { $what = 'no new commit on this branch' }
    $merged = 'no'
    if ($mergedBranches -contains $branch) { $merged = 'yes - merged into default branch' }
    $left = @()
    if ($conflictBranches -contains $branch) { $left += 'merge conflict with the default branch - left pushed, not merged' }
    if ($r.state -eq 'no-upstream') { $left += 'no remote configured for this repository' }
    if ($r.state -eq 'pushed-remote-ahead') { $left += 'remote has newer commits on this branch' }
    if ($r.state -eq 'local-ahead-remote') { $left += 'local commits not yet on the remote' }
    foreach ($sk in $skipped) { if ($sk -like ($branch + '*')) { $left += ('push skipped: ' + $sk) } }
    $pushedWhere = if ($remote) { $remote + ' :: ' + $branch } else { 'no remote configured' }
    [void]$csv.Add([pscustomobject]@{
      repo = $name; repo_path = $repo; branch = $branch
      what_was_committed = $what
      pushed_where = $pushedWhere
      merged = $merged
      what_is_left = (($left -join '; '))
      state = $st
    })
  }

  $allBranches = @()
  foreach ($r in $rows) { if ($r.state -ne 'remote-url') { $allBranches += $r.branch } }
  $pushedCount = @($allBranches | Where-Object { $_ -and $_ -ne '<remote:origin>' }).Count
  $totPushed += $pushedCount

  [void]$repoSummaries.Add([pscustomobject]@{
    repo = $name; repo_path = $repo; remote = $remote
    commits = $nCommits; files = $nFiles
    what = ($commitLines -join ' ; ')
    branches = $allBranches.Count
    merged = $mergedBranches.Count
    conflicts = $conflictBranches.Count
    held = ($held -join ', ')
    restored = $restored; deleted = $deleted
    skipped = ($skipped -join '; ')
  })
}
$csv | Export-Csv -Path "$docs\mavis-git-closeout-table.csv" -NoTypeInformation -Encoding UTF8
$repoSummaries | Export-Csv -Path "$tools\mavis-repo-summaries.csv" -NoTypeInformation -Encoding UTF8
Write-Output ('csv rows: ' + $csv.Count + ' repos: ' + $repoSummaries.Count)
Write-Output ("totals commits=" + $totCommits + " files=" + $totFiles + " restored=" + $totRestored + " deleted=" + $totDeleted + " merged=" + $totMerged + " conflicts=" + $totConflict + " held=" + $totHeld + " branchRows=" + $totPushed)
