$ErrorActionPreference='Stop'
$dist='C:\Users\D\mavis-outlier\closeout-report\dist'
Copy-Item 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-2026-12-10.md' (Join-Path $dist 'mavis-git-closeout-2026-12-10.md.txt') -Force
Copy-Item 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-table.csv' (Join-Path $dist 'mavis-git-closeout-table.csv') -Force
Get-ChildItem $dist | Select-Object Name,Length | Format-Table -AutoSize | Out-String
Write-Output ('screenshot exists: ' + (Test-Path 'C:\Users\D\Documents\mavis-flutter-app-cloud-workspace-2026-12-07\mavis\docs\shots\mavis-premium-market-after-405.png'))
