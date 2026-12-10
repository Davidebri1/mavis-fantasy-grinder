
$ErrorActionPreference='Continue'
$rows = Import-Csv 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-table.csv'
foreach($r in $rows){
  Write-Output ("### " + $r.repo)
  Write-Output ("    what: " + $r.what)
  Write-Output ("    branches: " + $r.branches)
  Write-Output ("    pushed: " + $r.pushed + "  merged: " + $r.merged)
  Write-Output ("    LEFT: " + $r.left)
}
