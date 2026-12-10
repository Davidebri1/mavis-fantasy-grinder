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
  if (-not (Test-Path -LiteralPath $p)) { $out += "$p :: MISSING"; continue }
  $gitDir = (git -C $p rev-parse --absolute-git-dir 2>$null)
  $common = (git -C $p rev-parse --git-common-dir 2>$null)
  $commonAbs = if ($common) { [System.IO.Path]::GetFullPath((Join-Path $p $common)) } else { '' }
  $branch = (git -C $p rev-parse --abbrev-ref HEAD 2>$null)
  $up = (git -C $p rev-parse --abbrev-ref '@{u}' 2>$null)
  $date = (git -C $p log -1 --format=%cI 2>$null)
  $sb1 = (git -C $p status -sb 2>$null | Select-Object -First 1)
  $n = @(git -C $p status --short 2>$null).Count
  $ab = ''
  if ($sb1 -match 'ahead (\d+)(, behind (\d+))?') { $ab = "ahead $($Matches[1]) behind $($Matches[3])" }
  elseif ($sb1 -match 'behind (\d+)') { $ab = "behind $($Matches[1])" }
  $rem = @(git -C $p remote 2>$null) -join ','
  $out += "$p :: br=$branch :: up=$up :: date=$date :: dirty=$n :: $ab :: remotes=$rem :: common=$commonAbs"
}
$out | Set-Content 'C:\Users\D\mavis-outlier\docs\_sweep_compact.txt' -Encoding UTF8
Write-Output ("COUNT=" + $out.Count)
