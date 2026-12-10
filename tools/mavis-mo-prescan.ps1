$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\mavis-outlier'
$nl=[string][char]10
$gi = Join-Path $m '.gitignore'
$ex = Get-Content $gi -Raw
if ($ex -notmatch 'tmp-wt-dfs') {
  Add-Content -Path $gi -Value ('# Scratch worktrees and one-off message files used during the closeout' + $nl + '.tmp-wt-dfs/' + $nl + 'tools/_msg_*.txt')
}
Write-Output '--- status before ---'
Write-Output ((RG $m @('status','--porcelain=v1')).Substring(0,300))
Write-Output '--- secret scan of staged-to-be files ---'
$files = RG $m @('diff','--name-only','HEAD') + ' ' + (RG $m @('ls-files','--others','--exclude-standard'))
$hits = @()
foreach ($f in ($files -split "`r?`n")) {
  $f=$f.Trim(); if (-not $f) { continue }
  $fp = Join-Path $m $f
  if (-not (Test-Path $fp)) { continue }
  if ((Get-Item $fp).Length -gt 2000000) { continue }
  $c = Get-Content $fp -Raw -ErrorAction SilentlyContinue
  if (-not $c) { continue }
  if ($c -match 'gsk_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{32,}|GOCSPX-[A-Za-z0-9_-]{10,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|[0-9]{10,}-[a-z0-9]+\.apps\.googleusercontent\.com') {
    $hits += $f
  }
}
Write-Output ('files with credential-like literals: ' + $hits.Count)
$hits | ForEach-Object { Write-Output ('  ' + $_) }
