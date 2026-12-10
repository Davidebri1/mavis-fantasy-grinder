$ErrorActionPreference='Continue'
$d='C:\Users\D\DFS Github'
$repo='Davidebri1/dfs-optimizer'
$branch='fantasy-grinder-current'
$wt='C:\Users\D\mavis-outlier\.tmp-wt-dfs'
if(Test-Path $wt){ Write-Output 'wt exists - reuse' } else { & git -C $d worktree add --detach $wt $branch 2>&1 | Select-Object -Last 2 }
Write-Output ('wt exists: ' + (Test-Path $wt))
$baseSha = (& git -C $d rev-parse origin/main).Trim()
$baseTree = (& git -C $d rev-parse ($baseSha + '^{tree}')).Trim()
Write-Output ('base=' + $baseSha.Substring(0,8) + ' tree=' + $baseTree.Substring(0,8))
$changed = @(git -C $d diff --name-only origin/main $branch)
Write-Output ('changed paths: ' + $changed.Count)
$need = @()
foreach($f in $changed){
  $full = Join-Path $wt ($f -replace '/','\')
  if(Test-Path -LiteralPath $full -PathType Leaf){ $need += $f }
}
Write-Output ('files to upload: ' + $need.Count)
$need | Select-Object -First 5 | ForEach-Object { Write-Output ('   ' + $_) }