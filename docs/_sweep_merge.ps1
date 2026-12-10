$ErrorActionPreference='SilentlyContinue'
$repos = @(
 'C:/Users/D/Documents/collider_flutter_ARGON_8474',
 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/feat-home-consensus-voting',
 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/feat-auto-20261207-ced20dda',
 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/feat-device-tester',
 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/feat-test-launcher',
 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/wp4-wp5',
 'C:/Users/D/Documents/collider_source_builds/flash41923',
 'C:/Users/D/Documents/collider_source_builds/argon-port-argon',
 'C:/Users/D/Documents/collider_source_builds/argon-port-flash',
 'C:/Users/D/Documents/collider_source_builds/argon-port-gemini',
 'C:/Users/D/Documents/mavis-collider-pane',
 'C:/Users/D/Documents/glm533flash-collider-files',
 'C:/Users/D/Documents/collider-source-Mimo',
 'C:/Users/D/Documents/collider-source-Mimo/.worktrees/premium-market-phone',
 'C:/Users/D/Documents/collider_crouton_alpha',
 'C:/Users/D/Documents/collider_flutter_ARGON_8474_CROUTON_ALPHA',
 'C:/Users/D/Documents/collider_flutter_ARGON_6420',
 'C:/Users/D/Documents/mavis-collider-6420',
 'C:/Users/D/Documents/glm533flash-collider',
 'C:/Users/D/Documents/collider_flutter_raycast/Collider_source_v8.4',
 'C:/Users/D/Documents/mavis-flutter-app-cloud-workspace-2026-12-07/mavis',
 'C:/Users/D/Documents/collider COS gauntlet',
 'C:/Users/D/Documents/collider_flutter__CLAUDE_live-models-consensus_20260927',
 'C:/Users/D/Documents/collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023',
 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON',
 'C:/Users/D/Documents/collider_flutter_CLAUDE_20261020',
 'C:/Users/D/Documents/gtoons'
)
foreach ($p in $repos) {
  if (-not (Test-Path -LiteralPath $p)) { continue }
  $cur = (git -C $p rev-parse --abbrev-ref HEAD 2>$null)
  $mainb = ''
  foreach ($m in @('main','master')) {
    git -C $p show-ref --verify --quiet ("refs/heads/" + $m)
    if ($LASTEXITCODE -eq 0) { $mainb = $m; break }
  }
  $wt = @(git -C $p worktree list --porcelain 2>$null)
  $mainCheckedOut = ''
  $curLine = ''
  for ($i=0; $i -lt $wt.Count; $i++) {
    if ($wt[$i] -like 'worktree *') { $wpath = $wt[$i].Substring(9) }
    if ($wt[$i] -like 'branch *') { $b = $wt[$i].Substring(7); if ($b -eq ("refs/heads/" + $mainb)) { $mainCheckedOut = $wpath } }
  }
  $ahead = ''; $behind = ''; $ancestor = 'n/a'
  if ($mainb -and $cur -ne $mainb -and $cur -ne 'HEAD') {
    $ahead = (git -C $p rev-list --count $mainb + ".." + $cur 2>$null)
    $behind = (git -C $p rev-list --count $cur + ".." + $mainb 2>$null)
    git -C $p merge-base --is-ancestor $mainb $cur 2>$null
    if ($LASTEXITCODE -eq 0) { $ancestor = 'mainIsAncestor=yes' } else { $ancestor = 'mainIsAncestor=no' }
  }
  Write-Output ("REPO=" + $p)
  Write-Output ("   cur=" + $cur + " mainBranch=" + $mainb + " " + $ancestor + " ahead=" + $ahead + " behind=" + $behind)
  Write-Output ("   mainCheckedOutAt=" + $mainCheckedOut)
  Write-Output ("   up=" + (git -C $p rev-parse --abbrev-ref '@{u}' 2>$null) + " sb=" + (git -C $p status -sb 2>$null | Select-Object -First 1))
}
