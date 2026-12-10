param([string]$ListFile)
$ErrorActionPreference = 'SilentlyContinue'
$Paths = Get-Content -LiteralPath $ListFile -Encoding UTF8 | Where-Object { $_.Trim() -ne '' }
foreach ($p in $Paths) {
  $p = $p.Trim()
  if (-not (Test-Path -LiteralPath $p)) { continue }
  $gd = Join-Path $p '.git'
  $kind = 'repo'
  $ptr = ''
  if (Test-Path -LiteralPath $gd) {
    $it = Get-Item -LiteralPath $gd
    if (-not $it.PSIsContainer) { $kind = 'worktree'; $ptr = (Get-Content -LiteralPath $gd -Raw).Trim() }
  }
  $pointsAt = @(git -C $p branch --points-at HEAD 2>$null) -join ', '
  $contains = @(git -C $p branch --contains HEAD 2>$null) -join ', '
  $branches = @(git -C $p branch 2>$null).Count
  Write-Output "===== $p"
  Write-Output "   kind=$kind ptr=$ptr"
  Write-Output "   pointsAt=[$pointsAt] contains=[$contains] localBranches=$branches"
}
