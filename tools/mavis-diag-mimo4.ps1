
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== diff local main -> origin/main (what origin has that local lacks) ==="
& git -C $m diff --stat main origin/main 2>$null | Select-Object -Last 3
Write-Output ""
Write-Output "=== are 9b05972's snapshot changes already in origin/main? ==="
Write-Output "-- diff 9b05972 vs origin/main (stat) --"
& git -C $m diff --stat 9b05972 origin/main 2>$null | Select-Object -Last 3
Write-Output ""
Write-Output "=== per-file: does local main differ from origin/main on conflicted files? ==="
foreach($f in @('.gitignore','lib/core/figma/figma_stage.dart','lib/core/theme/spatial_theme.dart','lib/core/vision/vision_kit.dart','lib/features/smartgen/widgets/sg_card_face.dart')){
  $a = & git -C $m rev-parse "main:$f" 2>$null
  $b = & git -C $m rev-parse "origin/main:$f" 2>$null
  $base = & git -C $m merge-base main origin/main
  $ba = & git -C $m rev-parse "$($base):$f" 2>$null
  $side = 'same'
  if($a -ne $b){
    if($a -eq $ba){ $side='local==BASE (origin changed it)' }
    elseif($b -eq $ba){ $side='origin==BASE (local changed it)' }
    else { $side='BOTH changed (real conflict)' }
  }
  Write-Output ("  " + $f.PadRight(46) + $side)
}
Write-Output ""
Write-Output "=== is 9b05972 (Dec-3 snapshot) content already in origin/main? ==="
& git -C $m log --oneline --all --source --grep="review snapshot 2026-12-03" 2>$null | Select-Object -First 3
Write-Output "-- branches containing 9b05972 --"
& git -C $m branch -a --contains 9b05972 2>&1
