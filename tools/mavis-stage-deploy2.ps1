$ErrorActionPreference='Stop'
$dist='C:\Users\D\mavis-outlier\closeout-report\dist'
Move-Item (Join-Path $dist 'mavis-git-closeout-2026-12-10.md') (Join-Path $dist 'mavis-git-closeout-2026-12-10.md.txt') -Force
Get-ChildItem $dist | Select-Object Name,Length | Format-Table -AutoSize | Out-String
