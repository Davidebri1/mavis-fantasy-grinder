$ErrorActionPreference='SilentlyContinue'
$audit = Get-Content -Raw 'C:\Users\D\mavis-outlier\tools\mavis-audit-state.json' | ConvertFrom-Json
$targets = @('session-52917-opus','session-37418-rollback-backup','feature/ambient-chat-card','review/oct25-41923-snapshot-2026-12-03','glm8474-fixes','fantasy-grinder-current','fantasy-grinder-root','session-8437-collider-unification','master','feature/mavis-memex-dropin-the-seer-gpt6','fix/premium-market-phone-layout','closeout/20261210-memex-dropin-mimo','closeout/20261210-collider-source-main-preserved','closeout/20261210--83535c6517b1-scratch-push-8474-clean-v3','the-seer-gpt6/main')
foreach ($t in $targets) {
  $hits = @($audit | Where-Object { $_.branch -eq $t })
  foreach ($h in $hits) { Write-Output ($t + '  ::  ' + $h.repo + '  ::  ' + $h.state) }
}
Write-Output '--- repos named gauntlet / Collider-8437 / The_Seer ---'
$audit | Where-Object { $_.repo -match 'gauntlet|Collider-8437|The_Seer|mavis-flutter-app-cloud' } | ForEach-Object { Write-Output ($_.repo + ' :: ' + $_.branch + ' :: ' + $_.state) } | Select-Object -First 40
