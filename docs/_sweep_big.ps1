param([string]$ListFile)
$ErrorActionPreference = 'SilentlyContinue'
$Paths = Get-Content -LiteralPath $ListFile -Encoding UTF8 | Where-Object { $_.Trim() -ne '' }
foreach ($p in $Paths) {
  $p = $p.Trim()
  if (-not (Test-Path -LiteralPath $p)) { continue }
  Write-Output "===== $p"
  Write-Output ("--BRANCH: " + (git -C $p rev-parse --abbrev-ref HEAD 2>$null))
  Write-Output "--MODIFIED:"
  git -C $p diff --name-status 2>$null | ForEach-Object { Write-Output ("   " + $_) }
  Write-Output "--UNTRACKED by top dir (count, totalMB):"
  $un = @(git -C $p ls-files --others --exclude-standard 2>$null)
  $g = @{}
  foreach ($u in $un) {
    $top = ($u -split '/')[0]
    if (-not $g.ContainsKey($top)) { $g[$top] = @(0,0) }
    $sz = 0
    $fi = Get-Item -LiteralPath (Join-Path $p $u) -ErrorAction SilentlyContinue
    if ($fi -and -not $fi.PSIsContainer) { $sz = $fi.Length }
    $g[$top][0] = $g[$top][0] + 1
    $g[$top][1] = $g[$top][1] + $sz
  }
  foreach ($k in ($g.Keys | Sort-Object)) {
    Write-Output ("   {0,-28} files={1,5}  {2,8:N1} MB" -f $k, $g[$k][0], ($g[$k][1]/1MB))
  }
  Write-Output "--SECRET-SCAN (changed+untracked, name/content):"
  $suspect = @()
  $names = @(git -C $p diff --name-only 2>$null) + @(git -C $p ls-files --others --exclude-standard 2>$null)
  foreach ($n in ($names | Select-Object -Unique)) {
    if ($n -match '(?i)\.env|secret|credential|apikey|api_key|token|password|.key$|.pem$|id_rsa|serviceaccount') { $suspect += "NAME: $n" }
  }
  if ($suspect.Count -eq 0) { Write-Output "   (no secret-like filenames)" } else { $suspect | Select-Object -First 30 | ForEach-Object { Write-Output ("   " + $_) } }
}
