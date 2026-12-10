
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== fix branch commits ==="
& git -C $m log --oneline origin/main..fix/premium-market-phone-layout
Write-Output "=== is fix branch pushed to origin? ==="
& git -C $m rev-parse fix/premium-market-phone-layout
& git -C $m rev-parse origin/fix/premium-market-phone-layout 2>$null
Write-Output "=== files changed in the fix ==="
& git -C $m diff --stat origin/main...fix/premium-market-phone-layout 2>$null
Write-Output "=== 2774fec contents (the code fix commit) ==="
& git -C $m show --stat --pretty=format:'%h %s' 2774fec 2>$null | Select-Object -First 12
Write-Output "=== bottom-left positioning present in fix branch? ==="
& git -C $m show fix/premium-market-phone-layout:lib/features/theme/premium_theme_market_view.dart 2>$null | Select-String -Pattern 'bottomLeft|_kInfoLeft|bottom:' | Select-Object -First 12
