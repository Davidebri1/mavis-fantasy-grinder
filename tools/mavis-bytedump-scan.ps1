$ErrorActionPreference='SilentlyContinue'
$scope = Get-Content -Raw 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' | ConvertFrom-Json
$out = @()
foreach ($s in $scope) {
  $repo = $s.path
  if (-not (Test-Path $repo)) { continue }
  $gitDir = (git -C $repo rev-parse --absolute-git-dir 2>$null | Out-String).Trim()
  if (-not $gitDir) { continue }
  # default branch
  $def = (git -C $repo symbolic-ref --short refs/remotes/origin/HEAD 2>$null | Out-String).Trim()
  if (-not $def) {
    foreach ($cand in @('main','master')) {
      if (git -C $repo show-ref --verify --quiet ("refs/heads/" + $cand)) { $def = $cand; break }
    }
  }
  if (-not $def) { continue }
  $shas = @{}
  git -C $repo ls-tree -r $def 2>$null | ForEach-Object {
    if ($_ -match '^[0-9]+ blob ([0-9a-f]{40})\t(.*)$') { $shas[$matches[1]] = $matches[2] }
  }
  $bad = @()
  if ($shas.Count -gt 0) {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName='git'; $psi.Arguments='-C "'+$repo+'" cat-file --batch'
    $psi.UseShellExecute=$false; $psi.RedirectStandardInput=$true; $psi.RedirectStandardOutput=$true
    $p=[System.Diagnostics.Process]::Start($psi)
    $sr = New-Object System.IO.StreamReader($p.StandardOutput.BaseStream, [System.Text.Encoding]::UTF8)
    foreach ($k in $shas.Keys) {
      $p.StandardInput.WriteLine($k)
      $hdr = $sr.ReadLine()
      if (-not $hdr) { break }
      if ($hdr -match '^[0-9a-f]{40} blob ([0-9]+)$') {
        $size = [int]$matches[1]
        $buf = New-Object char[] 8192
        $left = $size
        $head = ''
        $first = $true
        while ($left -gt 0) {
          $n = [Math]::Min(8192, $left)
          $read = $sr.Read($buf, 0, $n)
          if ($read -le 0) { break }
          if ($first) { $head = -join $buf[0..([Math]::Min(199,$read-1))]; $first = $false }
          $left -= $read
        }
        if ($head -match '^\d+(\r?\n\d+){3,}') { $bad += ($shas[$k] + ' :: ' + $k.Substring(0,8)) }
      }
    }
    $p.StandardInput.Close()
    $p.WaitForExit(10000) | Out-Null
  }
  $out += [pscustomobject]@{repo=$repo; default=$def; blobs=$shas.Count; byteDump=$bad}
}
$out | ConvertTo-Json -Depth 4 | Set-Content -Path 'C:\Users\D\mavis-outlier\tools\mavis-bytedump-scan.json' -Encoding UTF8
$tot = 0
foreach ($o in $out) { if ($o.byteDump -and $o.byteDump.Count -gt 0) { $tot += $o.byteDump.Count; Write-Output ($o.repo + ' [' + $o.default + '] -> ' + ($o.byteDump -join '; ')) } }
Write-Output ('repos scanned: ' + $out.Count + ' | byte-dump hits: ' + $tot)
