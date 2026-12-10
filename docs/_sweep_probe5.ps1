$ErrorActionPreference='SilentlyContinue'
$targets = @(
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
 'C:/Users/D/Documents/collider_flutter__CLAUDE_live-models-consensus_20260927',
 'C:/Users/D/Documents/collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023',
 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON',
 'C:/Users/D/Documents/collider_flutter_CLAUDE_20261020',
 'C:/Users/D/Documents/collider_flutter_ARGON_8474_CROUTON_ALPHA',
 'C:/Users/D/Documents/collider_crouton_alpha',
 'C:/Users/D/Documents/collider_flutter_ARGON_6420',
 'C:/Users/D/Documents/mavis-collider-6420'
)
foreach ($p in $targets) {
  if (-not (Test-Path -LiteralPath $p)) { continue }
  $cur = (git -C $p rev-parse --abbrev-ref HEAD)
  $mb = (git -C $p merge-base main $cur 2>$null)
  $mainTip = (git -C $p rev-parse main 2>$null)
  $ahead = (git -C $p rev-list --count ("main.." + $cur))
  $behind = (git -C $p rev-list --count ($cur + "..main"))
  $originMain = (git -C $p rev-parse origin/main 2>$null)
  $mainEqOrigin = if ($originMain -and $mainTip -and $originMain -eq $mainTip) { 'localMain==originMain' } else { 'localMain!=originMain' }
  Write-Output ("REPO=" + $p)
  Write-Output ("   cur=" + $cur + " aheadOfMain=" + $ahead + " behindMain=" + $behind + " " + $mainEqOrigin)
  Write-Output ("   mainTip=" + $mainTip + " mergeBase=" + $mb)
  Write-Output ("   remoteBranchesWithCur=" + ((git -C $p branch -r --points-at $cur 2>$null) -join ','))
}
Write-Output '### Mimo detached worktrees: remote branch at same sha'
$mimo = 'C:/Users/D/Documents/collider-source-Mimo'
foreach ($w in @('collider-source_v9_2_0','collider_source_builds/gh_main_9d86','collider_source_builds/gh_main_keyless','collider_source_builds/gh_v920o1','collider_source_builds/live_916h','collider_source_builds/main_v920','collider_source_builds/restore_live','collider_source_builds/gh_mvl','collider_source_builds/gh_v920n')) {
  $d = 'C:/Users/D/Documents/' + $w
  if (-not (Test-Path -LiteralPath $d)) { continue }
  $sha = (git -C $d rev-parse HEAD)
  $rb = ((git -C $mimo branch -r --points-at $sha 2>$null) -join ',')
  Write-Output ('  ' + $w + ' sha=' + $sha.Substring(0,8) + ' remoteAt=' + $rb)
}
Write-Output '### sizes'
foreach ($s in @('C:/Users/D/Documents/gtoons/.git','C:/Users/D/Documents/collider_flutter_ARGON_8474/.git','C:/Users/D/Documents/collider_flutter_CLAUDE ARGON/.git')) {
  $sum = (Get-ChildItem -LiteralPath $s -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
  Write-Output ('  ' + $s + ' MB=' + [math]::Round($sum/1MB,1))
}
