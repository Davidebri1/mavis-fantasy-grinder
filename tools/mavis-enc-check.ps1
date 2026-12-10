$ErrorActionPreference = 'Stop'
$pairsFile = $args[0]
$pairs = Get-Content -Raw $pairsFile | ConvertFrom-Json
function Get-BlobBytes($repo, $sha) {
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = 'git'
  $psi.Arguments = '-C "' + $repo + '" cat-file blob ' + $sha
  $psi.UseShellExecute = $false
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $p = [System.Diagnostics.Process]::Start($psi)
  $ms = New-Object System.IO.MemoryStream
  $p.StandardOutput.BaseStream.CopyTo($ms)
  $p.WaitForExit()
  return $ms.ToArray()
}
$results = @()
foreach ($p in $pairs) {
  $repo = $p.repo; $old = $p.old; $new = $p.new; $label = $p.label
  if (-not (Test-Path $repo)) { $results += [pscustomobject]@{label=$label;status='REPO MISSING'}; continue }
  $oldFiles = @{}
  git -C $repo ls-tree -r $old 2>$null | ForEach-Object {
    if ($_ -match '^[0-9]+ blob ([0-9a-f]{40})\t(.*)$') { $oldFiles[$matches[2]] = $matches[1] }
  }
  $changed = @()
  git -C $repo ls-tree -r $new 2>$null | ForEach-Object {
    if ($_ -match '^[0-9]+ blob ([0-9a-f]{40})\t(.*)$') {
      $sha = $matches[1]; $f = $matches[2]
      if (-not $oldFiles.ContainsKey($f) -or $oldFiles[$f] -ne $sha) { $changed += [pscustomobject]@{file=$f;sha=$sha} }
    }
  }
  $utf16 = @(); $bom = @()
  foreach ($c in $changed) {
    $bytes = Get-BlobBytes $repo $c.sha
    if ($bytes.Length -lt 2) { continue }
    if (($bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) -or ($bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF)) { $utf16 += $c.file }
    elseif ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { $bom += $c.file }
    else {
      $limit = [Math]::Min(400, $bytes.Length)
      for ($i = 0; $i -lt $limit; $i++) {
        if ($bytes[$i] -eq 0) { $utf16 += ($c.file + ' |NUL@' + $i); break }
      }
    }
  }
  $results += [pscustomobject]@{label=$label;repo=$repo;old=$old;new=$new;changed=$changed.Count;utf16=$utf16;utf8bom=$bom}
}
$results | ConvertTo-Json -Depth 5 | Set-Content -Path 'C:\Users\D\mavis-outlier\tools\mavis-enc-result.json' -Encoding UTF8
foreach ($r in $results) {
  $u = 'none'
  if ($r.utf16 -and $r.utf16.Count -gt 0) { $u = ($r.utf16 -join '; ') }
  Write-Output ($r.label + ' | changed=' + $r.changed + ' | UTF16=' + $u + ' | BOM=' + $r.utf8bom.Count)
}
