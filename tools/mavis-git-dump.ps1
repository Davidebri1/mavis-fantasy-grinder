
$ErrorActionPreference = 'SilentlyContinue'
$roots = @(
  'C:\Users\D\Documents','C:\Users\D\mavis-outlier','C:\Users\D\.collider-bg-pipeline',
  'C:\Users\D\collider_vision','C:\Users\D\.workspace','C:\Users\D\coolider web lov',
  'C:\Users\D\DFS Github','C:\Users\D\Downloads','C:\Users\D\flutter','C:\Users\D\untitled-project',
  'C:\Users\D\Documents\01_Active_Projects','C:\Users\D\Documents\Codex',
  'C:\Users\D\Movies\Hub\Projects\COL','C:\Users\D\.gemini\antigravity',
  'C:\Users\D\.local\share\opencode\worktree','C:\Users\D\Documents\.mavis-review'
)
$skip = 'node_modules|\\build\\|\\.dart_tool\\|site-packages|\\.pub-cache\\|AppData'
$repos = @{}
foreach ($r in $roots) {
  if (-not (Test-Path $r)) { continue }
  Get-ChildItem -Path $r -Force -Recurse -Depth 7 -ErrorAction SilentlyContinue -Attributes !ReparsePoint |
    Where-Object { $_.Name -eq '.git' -and $_.FullName -notmatch $skip } | ForEach-Object {
      $p = $_.Parent.FullName
      if (-not $repos.ContainsKey($p)) { $repos[$p] = $true }
    }
}
$out = @()
foreach ($p in ($repos.Keys | Sort-Object)) {
  $gitdir = (& git -C $p rev-parse --absolute-git-dir 2>$null)
  if (-not $gitdir) { continue }
  $common = (& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null)
  $isWorktree = ($gitdir -ne $common)
  $head = & git -C $p rev-parse --abbrev-ref HEAD 2>$null
  $branches = @()
  foreach ($b in (& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)|%(objectname:short)|%(upstream:short)' refs/heads 2>$null)) {
    if (-not $b) { continue }
    $parts = $b -split '\|'
    $branches += [pscustomobject]@{ name=$parts[0]; date=$parts[1]; sha=$parts[2]; upstream=$parts[3] }
  }
  $remotes = @()
  foreach ($b in (& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)|%(objectname:short)' refs/remotes 2>$null)) {
    if (-not $b) { continue }
    $parts = $b -split '\|'
    $remotes += [pscustomobject]@{ name=$parts[0]; date=$parts[1]; sha=$parts[2] }
  }
  $remoteUrls = @()
  foreach ($r2 in (& git -C $p remote -v 2>$null)) { $remoteUrls += $r2 }
  $worktrees = @()
  foreach ($w in (& git -C $p worktree list --porcelain 2>$null)) {
    if ($w -like 'worktree *') { $worktrees += $w.Substring(9) }
  }
  $stashes = @()
  foreach ($s in (& git -C $p stash list --format='%gd|%ci|%s' 2>$null)) { if ($s) { $stashes += $s } }
  $status = @(& git -C $p status --porcelain 2>$null)
  $dirtyCount = $status.Count
  $lastAny = & git -C $p log -1 --all --format='%cI' 2>$null
  $out += [pscustomobject]@{
    path=$p; gitdir=$gitdir; common=$common; isWorktree=$isWorktree; head=$head
    lastCommitAll=$lastAny; dirty=$dirtyCount; status=$status
    branches=$branches; remotes=$remotes; remoteUrls=$remoteUrls; worktrees=$worktrees; stashes=$stashes
  }
}
$out | ConvertTo-Json -Depth 5 | Out-File -FilePath 'C:\Users\D\mavis-outlier\tools\mavis-git-dump.json' -Encoding utf8
Write-Output ('REPOS=' + $out.Count)
$free = Get-PSDrive -PSProvider FileSystem | Select-Object Name,@{n='FreeGB';e={[math]::Round($_.Free/1GB,1)}},@{n='UsedGB';e={[math]::Round($_.Used/1GB,1)}}
$free | Format-Table -AutoSize | Out-String
