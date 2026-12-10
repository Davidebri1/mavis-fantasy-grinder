$ErrorActionPreference='Stop'
$m='C:\Users\D\mavis-outlier'
$gi = Join-Path $m '.gitignore'
$t=[IO.File]::ReadAllText($gi)
$nl = [string][char]10
$lines = @(
'',
'# Nested git worktrees (separate checkouts of this repo)',
'.worktrees/',
'',
'# Chrome profile used for browser automation (local state, cookies, caches)',
'mavis-chrome-alias/',
'',
'# Credential-bearing scratch exports - held back deliberately, never committed',
'.scratch/Collider-PRD 5.5.backup-before-R116.xlsx',
'.scratch/Collider-PRD 5.5.backup-before-R99-R115.xlsx',
'tmp/prd55_dump.txt'
''
)
$add = [string]::Join($nl, $lines)
if(-not $t.Contains('.worktrees/')){
  [IO.File]::WriteAllText($gi, $t + $add, (New-Object System.Text.UTF8Encoding($false)))
  Write-Output 'GITIGNORE UPDATED'
} else { Write-Output 'already present' }