
$ErrorActionPreference = 'SilentlyContinue'
$cutoff = [datetime]'2026-10-15'
$roots = @(
  'C:\Users\D\Documents','C:\Users\D\mavis-outlier','C:\Users\D\.collider-bg-pipeline',
  'C:\Users\D\collider_vision','C:\Users\D\.workspace','C:\Users\D\coolider web lov',
  'C:\Users\D\DFS Github','C:\Users\D\Downloads','C:\Users\D\flutter','C:\Users\D\untitled-project',
  'C:\Users\D\Documents\01_Active_Projects','C:\Users\D\Documents\Codex',
  'C:\Users\D\Movies\Hub\Projects\COL','C:\Users\D\.gemini\antigravity',
  'C:\Users\D\.local\share\opencode\worktree','C:\Users\D\Documents\.mavis-review'
)
$skip = 'node_modules|build/|\.dart_tool|\.git/|Podfile\.lock|\.gradle|site-packages'
$repos = @{}
foreach ($r in $roots) {
  if (-not (Test-Path $r)) { continue }
  Get-ChildItem -Path $r -Force -Recurse -Depth 7 -ErrorAction SilentlyContinue -Attributes !ReparsePoint |
    Where-Object { $_.Name -eq '.git' -and $_.FullName -notmatch $skip } | ForEach-Object {
      $p = $_.Parent.FullName
      if (-not $repos.ContainsKey($p)) { $repos[$p] = $true }
    }
}
$rows = @()
foreach ($p in ($repos.Keys | Sort-Object)) {
  $log = & git -C $p log -1 --format='%cI' 2>$null
  if (-not $log) { continue }
  $last = [datetime]::Parse($log)
  # active if recent commit OR dirty working tree OR has stashes
  $dirty = (& git -C $p status --porcelain 2>$null | Measure-Object).Count
  $stash = (& git -C $p stash list 2>$null | Measure-Object).Count
  $remotes = & git -C $p remote 2>$null
  $branch = & git -C $p rev-parse --abbrev-ref HEAD 2>$null
  $branches = & git -C $p for-each-ref --format='%(refname:short)|%(committerdate:iso8601)' refs/heads 2>$null
  $active = $false
  foreach ($b in $branches) { if ($b -and [datetime]::Parse(($b -split '\|')[1]) -ge $cutoff) { $active = $true } }
  if ($last -ge $cutoff -or $dirty -gt 0 -or $stash -gt 0 -or $active) {
    $rows += [pscustomobject]@{
      Path=$p; LastCommit=$last.ToString('yyyy-MM-dd'); Dirty=$dirty; Stash=$stash; Branch=$branch
      Remotes=($remotes -join ',')
    }
  }
}
$rows | Sort-Object LastCommit -Descending | ConvertTo-Json -Depth 3
