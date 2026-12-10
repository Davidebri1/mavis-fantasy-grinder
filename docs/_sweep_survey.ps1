$ErrorActionPreference = 'SilentlyContinue'
$info = Get-Content 'C:\Users\D\mavis-outlier\docs\_sweep_info.txt' -Encoding UTF8
$cutoff = [datetimeoffset]'2026-10-14T00:00:00-04:00'
$out = @()
foreach ($line in $info) {
  if ([string]::IsNullOrWhiteSpace($line) -or -not $line.Contains('|')) { continue }
  $f = $line.Split('|')
  if ($f.Count -lt 9) { continue }
  $p = $f[0].Trim()
  $d = $f[3].Trim()
  if ($d -eq '-') { $inScope = $true } else {
    try { $dt = [datetimeoffset]::Parse($d); $inScope = ($dt -ge $cutoff) } catch { $inScope = $false }
  }
  if (-not $inScope) { continue }
  if (-not (Test-Path -LiteralPath $p)) { $out += "$p|MISSING_PATH|"; continue }
  $isWt = (Test-Path -LiteralPath (Join-Path $p '.git')) -and -not (Get-Item -LiteralPath (Join-Path $p '.git') -ErrorAction SilentlyContinue).PSIsContainer
  $cd = git -C $p log -1 --format=%H|%cI|%s 2>$null
  $branch = (git -C $p rev-parse --abbrev-ref HEAD 2>$null)
  $up = (git -C $p rev-parse --abbrev-ref '@{u}' 2>$null)
  $sb = (git -C $p status -sb 2>$null) -join ' ~ '
  $short = @(git -C $p status --short 2>$null)
  $rem = (git -C $p remote -v 2>$null) -join ' ~ '
  $wt = if ($isWt) { 'WT' } else { 'REPO' }
  $out += "$p|$wt|$branch|$up|$cd|SB=$sb|DIRTY=$($short.Count)|REM=$rem|STATUS=[$(($short | Select-Object -First 60) -join ' ;; ')]"
}
$out | Set-Content 'C:\Users\D\mavis-outlier\docs\_sweep_live.txt' -Encoding UTF8
Write-Output ("IN_SCOPE_COUNT=" + $out.Count)
