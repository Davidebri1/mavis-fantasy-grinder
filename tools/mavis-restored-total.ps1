$ErrorActionPreference='SilentlyContinue'
$rows = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$tot=0
foreach ($r in $rows) { foreach ($x in @($r.restored)) { $tot += [int]$x.count } }
Write-Output ("TOTAL restored files = " + $tot)
$fc = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-final-commit.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
foreach ($r in $fc) { if (@($r.held).Count -gt 0) { Write-Output ('HELD ' + $r.repo + ' :: ' + ($r.held -join ' ; ')) } }
