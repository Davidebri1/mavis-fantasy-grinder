$ErrorActionPreference='Stop'
$tools='C:\Users\D\mavis-outlier\tools'; $docs='C:\Users\D\mavis-outlier\docs'
$nl=[string][char]10
$csv = Import-Csv "$docs\mavis-git-closeout-table.csv"
$groups = @{}
$order = New-Object System.Collections.ArrayList
foreach ($r in $csv) {
  if (-not $groups.ContainsKey($r.repo_path)) { $groups[$r.repo_path] = New-Object System.Collections.ArrayList; [void]$order.Add($r.repo_path) }
  [void]$groups[$r.repo_path].Add($r)
}
$lines = New-Object System.Collections.ArrayList
foreach ($repo in $order) {
  $rows = $groups[$repo]
  $name = $rows[0].repo
  $commits=@(); $pushed=@(); $merged=@(); $left=@()
  foreach ($r in $rows) {
    if ($r.what_was_committed -and $r.what_was_committed -ne 'no new commit on this branch') { $commits += ($r.branch + ': ' + $r.what_was_committed) }
    if ($r.pushed_where -and $r.pushed_where -ne 'no remote configured') {
      $short = ($r.pushed_where -split ' :: ')[0] -replace 'https://github.com/',''
      $pushed += ($r.branch + ' -> ' + $short)
    }
    if ($r.merged -like 'yes*') { $merged += ($r.branch + ' -> ' + $r.merged) }
    if ($r.what_is_left) { $left += ($r.branch + ': ' + $r.what_is_left) }
  }
  $c = if ($commits.Count -gt 0) { (($commits | Select-Object -First 3) -join '<br>') + $(if ($commits.Count -gt 3) { '<br>... ' + ($commits.Count - 3) + ' more' } else { '' }) } else { 'no new commit needed' }
  $p = if ($pushed.Count -gt 0) { (($pushed | Select-Object -First 4) -join '<br>') + $(if ($pushed.Count -gt 4) { '<br>... ' + ($pushed.Count - 4) + ' more' } else { '' }) } else { 'no remote configured' }
  $mg = if ($merged.Count -gt 0) { $merged -join '<br>' } else { 'no' }
  $l = if ($left.Count -gt 0) { (($left | Select-Object -First 3) -join '<br>') + $(if ($left.Count -gt 3) { '<br>... ' + ($left.Count - 3) + ' more' } else { '' }) } else { 'nothing outstanding' }
  [void]$lines.Add('| ' + $name + ' | ' + $rows.Count + ' | ' + $c + ' | ' + $p + ' | ' + $mg + ' | ' + $l + ' |')
}
$head = Get-Content "$tools\_report_head.md" -Raw
$tail = Get-Content "$tools\_report_tail.md" -Raw
$md = $head.TrimEnd() + $nl + $nl + ($lines -join $nl) + $nl + $tail
Set-Content -Path "$docs\mavis-git-closeout-2026-12-10.md" -Value $md -Encoding UTF8
Write-Output ('report bytes: ' + $md.Length + ' | repo rows: ' + $lines.Count)
