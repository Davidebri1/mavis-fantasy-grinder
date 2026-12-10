$ErrorActionPreference='SilentlyContinue'
Write-Output '### glm533flash-collider launch_configurator_sheet diff'
git -C 'C:/Users/D/Documents/glm533flash-collider' diff -- lib/features/launch/launch_configurator_sheet.dart
Write-Output '### mavis-collider-6420 diffs'
git -C 'C:/Users/D/Documents/mavis-collider-6420' diff
Write-Output '### mavis-collider-6420 new motion file'
Get-Content -LiteralPath 'C:/Users/D/Documents/mavis-collider-6420/lib/core/motion/shared_flight.dart' -TotalCount 20
Write-Output '### The_Seer_GPT6 log head'
Get-Content -LiteralPath 'C:/Users/D/Documents/The_Seer_GPT6/dev/flutter_cmd_log.txt' -TotalCount 8
Write-Output '### gauntlet genie client head'
Get-Content -LiteralPath 'C:/Users/D/Documents/collider COS gauntlet/lib/features/smartgen/services/genie_ai_client.dart' -TotalCount 12
Write-Output '### ARGON8474 market poster restore report'
Get-Content -LiteralPath 'C:/Users/D/Documents/collider_flutter_ARGON_8474/dev/mavis-market-poster-restore/restore-report.json' -TotalCount 20
Write-Output '### ARGON8474 QA doc heads'
Get-Content -LiteralPath 'C:/Users/D/Documents/collider_flutter_ARGON_8474/docs/QA_mavis-market-poster-resolution.md' -TotalCount 12
Write-Output '### ARGON8474 stutter QA head'
Get-Content -LiteralPath 'C:/Users/D/Documents/collider_flutter_ARGON_8474/docs/QA_mavis-pc-stutter-and-display.md' -TotalCount 12
Write-Output '### flash41923 code diff sample (smartgen screen)'
git -C 'C:/Users/D/Documents/collider_source_builds/flash41923' diff --stat -- lib/features/smartgen/screens/smartgen_screen.dart lib/features/browser/screens/in_app_browser_sheet.dart