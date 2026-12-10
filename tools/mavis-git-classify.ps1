
$ErrorActionPreference='SilentlyContinue'
$cut='2026-10-15'
$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-git-dump.json' -Raw | ConvertFrom-Json
$out = @()
foreach ($r in $repos) {
  $p = $r.path
  if (-not (Test-Path $p)) { continue }
  $gd = (& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null)
  if (-not $gd) { continue }
  $common = (& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null)
  if (-not $common) { $common = $gd }
  if ($common -ne $gd) { continue }   # linked worktree -> covered by parent
  $branches = @()
  foreach ($b in $r.branches) {
    if (-not $b.name) { continue }
    if ($b.date -lt $cut) { continue }
    $upstream = $b.upstream
    $ahead=-1; $behind=-1
    if ($upstream) { $ab = (& git -C $p rev-list --left-right --count "$upstream...$b.name" 2>$null); if ($ab) { $c=$ab -split '\s+'; $ahead=[int]$c[0]; $behind=[int]$c[1] } }
    $branches += [pscustomobject]@{ name=$b.name; date=$b.date; sha=$b.sha; upstream=$upstream; ahead=$ahead; behind=$behind }
  }
  if ($branches.Count -eq 0) { continue }
  $remoteNames = @(& git -C $p remote 2>$null)
  $def = $null
  $defRef = (& git -C $p symbolic-ref --short refs/remotes/origin/HEAD 2>$null)
  if ($defRef) { $def = $defRef -replace '^origin/','' }
  if (-not $def) { if ($branches.name -contains 'main') { $def='main' } elseif ($branches.name -contains 'master') { $def='master' } }
  $out += [pscustomobject]@{
    path=$p; defaultBranch=$def; remotes=$remoteNames
    hasIdentity=[bool](& git -C $p config user.email)
    dirty=$r.dirty; stashes=@($r.stashes).Count; branches=$branches
  }
}
$out | ConvertTo-Json -Depth 6 | Out-File 'C:\Users\D\mavis-outlier\tools\mavis-git-classify.json' -Encoding utf8
Write-Output ('repos_in_scope=' + $out.Count)
foreach($o in $out){ Write-Output ('  ' + $o.path + ' | def=' + $o.defaultBranch + ' | branches=' + $o.branches.Count + ' | dirty=' + $o.dirty + ' | identity=' + $o.hasIdentity) }
