$ErrorActionPreference='Stop'
$root='C:\Users\D\mavis-outlier\closeout-report'
$dist=Join-Path $root 'dist'; $src=Join-Path $root 'source'
foreach ($d in @($dist,$src)) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d | Out-Null } }
Copy-Item 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-2026-12-10.html' (Join-Path $dist 'index.html') -Force
Copy-Item 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-2026-12-10.md' (Join-Path $dist 'mavis-git-closeout-2026-12-10.md') -Force
Copy-Item 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-table.csv' (Join-Path $dist 'mavis-git-closeout-table.csv') -Force
Copy-Item 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-2026-12-10.md' (Join-Path $src 'mavis-git-closeout-2026-12-10.md') -Force
Copy-Item 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-table.csv' (Join-Path $src 'mavis-git-closeout-table.csv') -Force
Copy-Item 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-2026-12-10.html' (Join-Path $src 'mavis-git-closeout-2026-12-10.html') -Force
$toolsSrc='C:\Users\D\mavis-outlier\tools'
Get-ChildItem $toolsSrc -Filter 'mavis-*' -File | Where-Object { $_.Extension -in @('.ps1','.json','.jsonl','.csv') } | Copy-Item -Destination $src -Force
Get-ChildItem $dist | Select-Object Name, Length | Format-Table -AutoSize | Out-String
Write-Output ('dist files: ' + (Get-ChildItem $dist -File).Count + ' | source files: ' + (Get-ChildItem $src -File).Count)
