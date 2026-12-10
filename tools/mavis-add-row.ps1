$ErrorActionPreference='Stop'
$tools='C:\Users\D\mavis-outlier\tools'; $docs='C:\Users\D\mavis-outlier\docs'
$nl=[string][char]10
$csv = Import-Csv "$docs\mavis-git-closeout-table.csv"
# add the remote-only published branch
$exists = $csv | Where-Object { $_.repo_path -eq 'C:\Users\D\Documents\collider-source-Mimo' -and $_.branch -eq 'closeout/20261210-memex-dropin-mimo' }
if (-not $exists) {
  $csv += [pscustomobject]@{
    repo='collider-source-Mimo'; repo_path='C:\Users\D\Documents\collider-source-Mimo'; branch='closeout/20261210-memex-dropin-mimo'
    what_was_committed='closeout 2026-12-10: memex platform abstraction (mavis_platform.dart) and related service updates @ e90fa14; closeout 2026-12-10: restore the Gemini OAuth service source in third_party/memex @ 3a4aadd'
    pushed_where='Davidebri1/collider-source :: closeout/20261210-memex-dropin-mimo (e90fa14 -> 3a4aadd)'
    merged='no - published under a distinct branch name'
    what_is_left='remote-only branch: the branch history still carries the Google OAuth client id, which is already reachable on the remote, so GitHub push protection re-scans it; the work was published under a new branch name instead of rewriting published history'
    state='published under a distinct branch name'
  }
}
$csv | Export-Csv -Path "$docs\mavis-git-closeout-table.csv" -NoTypeInformation -Encoding UTF8
Write-Output ('csv rows = ' + $csv.Count)
