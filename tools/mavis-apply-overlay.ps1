$ErrorActionPreference='Stop'
$tools='C:\Users\D\mavis-outlier\tools'; $docs='C:\Users\D\mavis-outlier\docs'
$csv = Import-Csv "$docs\mavis-git-closeout-table.csv"
$overlay = Get-Content -Raw "$tools\mavis-closeout-overlay.json" | ConvertFrom-Json
$applied = 0
foreach ($o in $overlay) {
  foreach ($row in $csv) {
    if ($row.repo_path -eq $o.repo -and $row.branch -eq $o.branch) {
      $row.what_was_committed = $o.commit
      $row.pushed_where = $o.pushed
      $row.merged = $o.merged
      $row.what_is_left = $o.left
      $applied++
    }
  }
}
$csv | Export-Csv -Path "$docs\mavis-git-closeout-table.csv" -NoTypeInformation -Encoding UTF8
Write-Output ("overlay applied to " + $applied + " of " + $overlay.Count + " rows; csv rows = " + $csv.Count)
$stateCounts = @{}
foreach ($r in $csv) { $k=$r.state; if ($stateCounts.ContainsKey($k)) { $stateCounts[$k]++ } else { $stateCounts[$k]=1 } }
$stateCounts.GetEnumerator() | ForEach-Object { Write-Output ("  " + $_.Key + " = " + $_.Value) }
