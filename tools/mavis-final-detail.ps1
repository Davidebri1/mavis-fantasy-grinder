$ErrorActionPreference='SilentlyContinue'
$audit = Get-Content -Raw 'C:\Users\D\mavis-outlier\tools\mavis-audit-state.json' | ConvertFrom-Json
Write-Output '--- local-ahead-remote ---'
$audit | Where-Object { $_.state -eq 'local-ahead-remote' } | ForEach-Object { Write-Output ($_.repo + ' :: ' + $_.branch + ' :: ' + $_.detail) }
Write-Output '--- no-upstream (15) ---'
$audit | Where-Object { $_.state -eq 'no-upstream' } | ForEach-Object { Write-Output ($_.repo + ' :: ' + $_.branch) }
