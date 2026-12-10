
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
& git -C $m fetch origin 2>&1 | Select-Object -First 2

Write-Output "=== STEP 1: merge the premium fix into origin/main (plumbing, no checkout) ==="
$base = & git -C $m rev-parse origin/main
$fix  = & git -C $m rev-parse fix/premium-market-phone-layout
Write-Output ("origin/main = " + $base.Substring(0,8) + "   fix = " + $fix.Substring(0,8))
$mt = @(& git -C $m merge-tree --write-tree --name-only origin/main fix/premium-market-phone-layout 2>&1)
Write-Output ("merge-tree exit=" + $LASTEXITCODE)
if($LASTEXITCODE -ne 0){ Write-Output "CONFLICT - aborting"; $mt | Select-Object -First 8; exit 1 }
$tree = ($mt | Select-Object -First 1).Trim()
Write-Output ("merge tree = " + $tree.Substring(0,12))
$msg = "Merge branch 'fix/premium-market-phone-layout' into main

Premium theme market: full-bleed on phone, the title block anchored bottom-left
with the counter above it. Verified with 405px phone captures (before/after).
Title fix for collider source main."
$newc = & git -C $m commit-tree $tree -p origin/main -p fix/premium-market-phone-layout -m $msg 2>&1
if($LASTEXITCODE -ne 0){ Write-Output ("commit-tree FAILED: " + ($newc -join ' ')); exit 1 }
Write-Output ("new merge commit = " + $newc.Substring(0,8))

Write-Output ""
Write-Output "=== STEP 2: fast-forward origin/main to it and push (no force) ==="
$out = @(& git -C $m push origin "$($newc):refs/heads/main" 2>&1)
Write-Output ("push exit=" + $LASTEXITCODE)
$out | Select-Object -First 6
if($LASTEXITCODE -eq 0){
  Write-Output ""
  Write-Output "=== STEP 3: update local main tracking ref + preserve the unpushed local commits ==="
  # local main has 4 commits not on origin; keep them on a preservation branch (no deletion)
  & git -C $m branch closeout/20261210-collider-source-main-preserved main 2>&1 | Out-Null
  $pout = @(& git -C $m push origin "closeout/20261210-collider-source-main-preserved:refs/heads/closeout/20261210-collider-source-main-preserved" 2>&1)
  Write-Output ("preservation branch push exit=" + $LASTEXITCODE)
  $pout | Select-Object -First 4
}
Write-Output ""
Write-Output "=== VERIFY: origin/main now contains the fix? ==="
& git -C $m fetch origin 2>&1 | Out-Null
& git -C $m log --oneline -3 origin/main
Write-Output "-- fix commit is an ancestor of origin/main? --"
& git -C $m merge-base --is-ancestor fix/premium-market-phone-layout origin/main
Write-Output ("exit=" + $LASTEXITCODE + " (0 = yes, the fix is in main)")
Write-Output "-- bottom-left code present in origin/main? --"
& git -C $m show origin/main:lib/features/theme/premium_theme_market_view.dart 2>$null | Select-String -Pattern 'Alignment.bottomLeft|_kInfoLeft = 20' | Select-Object -First 4
