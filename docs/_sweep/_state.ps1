param([string]$ListFile, [string]$OutFile)
$ErrorActionPreference = 'Continue'
$paths = Get-Content $ListFile -Encoding UTF8 | Where-Object { $_.Trim() -ne '' }
$out = New-Object System.Collections.Generic.List[string]
foreach ($p in $paths) {
  if (-not (Test-Path -LiteralPath $p)) { continue }
  $inside = git -C $p rev-parse --is-inside-work-tree 2>$null
  if ($inside -ne 'true') { continue }
  $log = git -C $p log -1 --format='%cI|%h|%s' 2>$null
  if (-not $log) { $out.Add("$p|NOCOMMIT|||"); continue }
  $parts = $log -split '\|',3
  $date = $parts[0]; $sha = $parts[1]; $subj = $parts[2]
  $br = (git -C $p rev-parse --abbrev-ref HEAD 2>$null)
  $up = (git -C $p rev-parse --abbrev-ref '@{u}' 2>$null)
  if (-not $up) { $up = '-' }
  $ab = (git -C $p status -sb 2>$null | Select-Object -First 1)
  $dirty = (git -C $p status --short 2>$null | Measure-Object).Count
  $rem = (git -C $p remote -v 2>$null | Where-Object { $_ -match 'github.com/Davidebri1|\.git\s' } | ForEach-Object { ($_ -split '\s+')[0] + ':' + (($_ -split '\s+')[1]) }) -join ' '
  $out.Add("$p|$date|$sha|$br|$up|$dirty|$ab|$rem")
}
$out | Set-Content -Path $OutFile -Encoding UTF8
Write-Output ('rows=' + $out.Count)