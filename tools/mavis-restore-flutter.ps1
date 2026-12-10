$ErrorActionPreference='Continue'
$r='C:\Users\D\Documents\mavis-flutter-app-cloud-workspace-2026-12-07\mavis'
Write-Output '--- before: staged summary ---'
git -C $r diff --cached --stat | Select-Object -Last 2
# the staged tree equals an ancestor commit (a85f200) and would revert the premium fix -> restore HEAD
& git -C $r reset --hard HEAD 2>&1 | Select-Object -Last 2
Write-Output '--- after ---'
git -C $r status --porcelain | Select-Object -First 10
Write-Output '--- premium fix present again? ---'
Select-String -Path "$r\lib\features\theme\premium_theme_market_view.dart" -Pattern '_kInfoLeft|Alignment.bottomLeft' | Select-Object -First 4
Write-Output ('QA doc on disk: ' + (Test-Path "$r\docs\QA_premium-market-phone-layout.md"))
Write-Output ('shots on disk: ' + (Test-Path "$r\docs\shots\mavis-premium-market-after-405.png"))