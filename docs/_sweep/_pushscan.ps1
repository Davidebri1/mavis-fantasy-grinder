param([string]$StateFile, [string]$OutFile)
$ErrorActionPreference = 'Continue'
$out = New-Object System.Collections.Generic.List[string]
foreach ($line in (Get-Content $StateFile -Encoding UTF8)) {
  $p = $line -split '\|'
  if ($p.Count -lt 7) { continue }
  $repo = $p[0]; $date = $p[1]; $br = $p[3]; $up = $p[4]; $dirty = $p[5]
  if (-not $date) { continue }
  $parts = @()
  foreach ($rname in (git -C $repo remote 2>$null)) {
    $url = (git -C $repo remote get-url $rname 2>$null)
    if ($br -eq 'HEAD') { $parts += ($rname + ' [detached]'); continue }
    $ref = $rname + '/' + $br
    $ahead = (git -C $repo rev-list --count $ref + '..' + $br 2>$null)
    $behind = (git -C $repo rev-list --count $br + '..' + $ref 2>$null)
    if (-not $ahead) { $ahead='NOREF'; $behind='NOREF' }
    $parts += ($rname + '[' + $url + '] ahead:' + $ahead + ' behind:' + $behind)
  }
  $out.Add(($repo + '|' + $date.Substring(0,10) + '|' + $br + '|up=' + $up + '|dirty=' + $dirty + '|' + ($parts -join '  ')))
}
$out | Set-Content -Path $OutFile -Encoding UTF8
Write-Output ('rows=' + $out.Count)