$ErrorActionPreference='SilentlyContinue'
Write-Output '### core.worktree resolution'
foreach ($d in @('C:/Users/D/Documents/collider_flutter_OCT25_HIGHLIGHT_41923','C:/Users/D/Documents/collider_source_builds/flash41923')) {
  $gd = (git -C $d rev-parse --absolute-git-dir)
  $cw = (git -C $d config --get core.worktree)
  Write-Output ("  " + $d + " -> gitdir=" + $gd + " core.worktree=" + $cw)
}
Write-Output '### staged state feat-home-consensus-voting'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/feat-home-consensus-voting' status --short
Write-Output '### ARGON8474 remote branches'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474' branch -r
Write-Output '### MIMO remote branches'
git -C 'C:/Users/D/Documents/collider-source-Mimo' branch -r
Write-Output '### ARGON8474 branch tracking config'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474' config --get-regexp '^branch.'
Write-Output '### PUSH AUTH DRY RUN'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474' push --dry-run github_8474 closeout/base-8474 2>&1 | Select-Object -First 8
Write-Output '### gtoons lib/assets breakdown'
foreach ($base in @('C:/Users/D/Documents/gtoons/lib/web/assets','C:/Users/D/Documents/gtoons/assets')) {
  Get-ChildItem -LiteralPath $base -Directory | ForEach-Object {
    $s = (Get-ChildItem $_.FullName -Recurse -File | Measure-Object Length -Sum).Sum
    $c = (Get-ChildItem $_.FullName -Recurse -File).Count
    Write-Output ('  ' + $_.Name + ' files=' + $c + ' MB=' + [math]::Round($s/1MB,1))
  }
}
Write-Output '### CLAUDE ARGON untracked group counts'
git -C 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON' ls-files --others --exclude-standard | Where-Object { $_ -match '/' } | ForEach-Object { ($_ -split '/')[0..1] -join '/' } | Group-Object | Sort-Object Count -Descending | Select-Object -First 20 | ForEach-Object { Write-Output ('  ' + $_.Name + ' ' + $_.Count) }
