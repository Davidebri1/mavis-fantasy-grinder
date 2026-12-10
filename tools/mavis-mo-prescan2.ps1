$ErrorActionPreference='SilentlyContinue'
$m='C:\Users\D\mavis-outlier'
$files = New-Object System.Collections.ArrayList
$status = git -C $m status --porcelain=v1
foreach ($line in $status) {
  if (-not $line) { continue }
  $p = $line.Substring(3).Trim()
  if ($p -match ' -> ') { $p = ($p -split ' -> ')[-1] }
  $p = $p.Trim('"')
  [void]$files.Add($p)
}
Write-Output ('candidate files: ' + $files.Count)
$hits = @()
foreach ($f in $files) {
  $fp = Join-Path $m $f
  if (-not (Test-Path -LiteralPath $fp)) { continue }
  $it = Get-Item -LiteralPath $fp
  if ($it.PSIsContainer) { continue }
  if ($it.Length -gt 3000000) { continue }
  $c = Get-Content -LiteralPath $fp -Raw
  if (-not $c) { continue }
  if ($c -match 'gsk_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{32,}|GOCSPX-[A-Za-z0-9_-]{10,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|[0-9]{10,}-[a-z0-9]+\.apps\.googleusercontent\.com|gho_[A-Za-z0-9]{20,}') { $hits += $f }
}
Write-Output ('files with credential-like literals: ' + $hits.Count)
$hits | ForEach-Object { Write-Output ('  ' + $_) }
Write-Output '--- list of candidate files ---'
$files | ForEach-Object { Write-Output ('  ' + $_) }
