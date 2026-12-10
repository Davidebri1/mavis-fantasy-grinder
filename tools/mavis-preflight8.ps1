
$ErrorActionPreference='Continue'
function Section([string]$t){ Write-Output ("=== " + $t + " ===") }

function RefCheck($repo, $path, $label){
  $hits = @(& git -C $repo grep -n -F -- $path HEAD 2>$null)
  $self = $hits | Where-Object { $_ -like "*:$path*" }
  $others = $hits | Where-Object { $_ -notlike "*:$path*" }
  Write-Output ("  [" + $label + "] " + $path + " -> refs=" + $others.Count)
  $others | Select-Object -First 3 | ForEach-Object { Write-Output ("      " + $_) }
}

Section "opencode worktree: 6 deleted fantasy_grinder components"
$ow='C:\Users\D\.local\share\opencode\worktree\221c160e7278031e2c84b6fd6044b73153b3f471\g5-gauntlet-opencode-go-minimax-m3-1'
foreach($f in @('fantasy_grinder/frontend/react/src/components/LineupCard.tsx','fantasy_grinder/frontend/react/src/components/LineupResultsPanel.tsx','fantasy_grinder/frontend/react/src/components/OptimizerSettingsCard.tsx')){
  RefCheck $ow $f 'opencode'
}
& git -C $ow diff --name-only --diff-filter=D

Section "ARGON flash41923: 7 deleted files"
$fl='C:\Users\D\Documents\collider_source_builds\flash41923'
& git -C $fl diff --name-only --diff-filter=D
foreach($f in @('lib/core/theme/living_stardust_overlay.dart','lib/core/theme/spatial_theme.dart','lib/core/theme/specular_border.dart')){
  RefCheck $fl $f 'flash41923'
}

Section "gauntlet: 4 deleted dart files"
$g='C:\Users\D\Documents\collider COS gauntlet'
foreach($f in @('lib/features/browser/screens/in_app_browser_sheet.dart','lib/features/files/screens/files_screen.dart','lib/features/market/screens/market_screen.dart','lib/features/market/screens/market_screen.dart')){
  RefCheck $g $f 'gauntlet'
}

Section "collider_source_v9_2_0: deleted artifact PNGs referenced?"
$v='C:\Users\D\Documents\collider_source_v9_2_0'
& git -C $v diff --name-only --diff-filter=D | Select-Object -First 12

Section "Mimo repo: default branch checked out where?"
& git -C 'C:\Users\D\Documents\collider-source-Mimo' worktree list
Write-Output "-- local main vs origin/main --"
& git -C 'C:\Users\D\Documents\collider-source-Mimo' rev-list --left-right --count origin/main...main
Write-Output "-- is 969c975 == origin/main? --"
& git -C 'C:\Users\D\Documents\collider-source-Mimo' rev-parse origin/main
& git -C 'C:\Users\D\Documents\collider-source-Mimo' rev-parse 969c975
Write-Output "-- main contains 969c975? --"
& git -C 'C:\Users\D\Documents\collider-source-Mimo' merge-base --is-ancestor 969c975 main; Write-Output ("exit=" + $LASTEXITCODE)
Write-Output "-- branches in Mimo --"
& git -C 'C:\Users\D\Documents\collider-source-Mimo' for-each-ref --format='%(refname:short)|%(committerdate:short)|%(upstream:short)' refs/heads
