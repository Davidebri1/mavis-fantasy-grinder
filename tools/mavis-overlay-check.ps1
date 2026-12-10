$ErrorActionPreference='Stop'
$docs='C:\Users\D\mavis-outlier\docs'
$csv = Import-Csv "$docs\mavis-git-closeout-table.csv"
$overlay = Get-Content -Raw 'C:\Users\D\mavis-outlier\tools\mavis-closeout-overlay.json' | ConvertFrom-Json
foreach ($o in $overlay) {
  $hit = $false
  foreach ($row in $csv) { if ($row.repo_path -eq $o.repo -and $row.branch -eq $o.branch) { $hit = $true } }
  if (-not $hit) {
    Write-Output ('UNMATCHED: repo=' + $o.repo + ' branch=' + $o.branch)
    $cand = $csv | Where-Object { $_.repo_path -eq $o.repo } | Select-Object -ExpandProperty branch
    Write-Output ('   repo branches: ' + ($cand -join ' | '))
  }
}
