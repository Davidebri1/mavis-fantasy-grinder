param([string]$ListFile)
$ErrorActionPreference = 'SilentlyContinue'
$Paths = Get-Content -LiteralPath $ListFile -Encoding UTF8 | Where-Object { $_.Trim() -ne '' }
foreach ($p in $Paths) {
  $p = $p.Trim()
  if (-not (Test-Path -LiteralPath $p)) { continue }
  Write-Output "===== $p"
  Write-Output ("--BRANCH: " + (git -C $p rev-parse --abbrev-ref HEAD 2>$null) + "  HEAD=" + (git -C $p rev-parse --short HEAD 2>$null))
  Write-Output "--RECENT:"
  git -C $p log --oneline -3 2>$null | ForEach-Object { Write-Output ("   " + $_) }
  Write-Output "--DIFFSTAT:"
  git -C $p diff --stat 2>$null | Select-Object -Last 40 | ForEach-Object { Write-Output ("   " + $_) }
  Write-Output "--UNTRACKED (size KB):"
  $un = @(git -C $p ls-files --others --exclude-standard 2>$null)
  $shown = 0
  foreach ($u in $un) {
    if ($shown -ge 45) { Write-Output "   ... ($($un.Count - $shown) more untracked)"; break }
    $fi = Get-Item -LiteralPath (Join-Path $p $u) -ErrorAction SilentlyContinue
    if ($fi -and $fi.PSIsContainer) { Write-Output ("   DIR  $u"); }
    elseif ($fi) { Write-Output ("   {0,9:N0}  {1}" -f ($fi.Length/1KB), $u) }
    else { Write-Output ("   ?          $u") }
    $shown++
  }
  if ($un.Count -le 45) { Write-Output "   (untracked total: $($un.Count))" }
}
