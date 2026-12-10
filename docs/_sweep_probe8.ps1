$ErrorActionPreference='SilentlyContinue'
Write-Output '### flash41923 vs OCT25: gitignore + check-ignore on a docs file'
foreach ($d in @('C:/Users/D/Documents/collider_source_builds/flash41923','C:/Users/D/Documents/collider_flutter_OCT25_HIGHLIGHT_41923')) {
  Write-Output ('  --- ' + $d)
  Write-Output ('    .gitignore exists=' + (Test-Path (Join-Path $d '.gitignore')))
  if (Test-Path (Join-Path $d '.gitignore')) { Get-Content (Join-Path $d '.gitignore') | Where-Object { $_ -match 'docs|shots|assets' } | ForEach-Object { Write-Output ('      ' + $_) } }
  git -C $d check-ignore -v 'docs/QA_mavis-collider-consensus-defect-2026-11-22.md' 2>&1 | ForEach-Object { Write-Output ('      ignore: ' + $_) }
  Write-Output ('    status count=' + @(git -C $d status --short).Count)
  Write-Output ('    tracked docs files=' + @(git -C $d ls-files -- docs).Count)
  Write-Output ('    on-disk docs files=' + @(Get-ChildItem -LiteralPath (Join-Path $d 'docs') -Recurse -File -ErrorAction SilentlyContinue).Count)
}
Write-Output '### mavis-collider-pane pubspec diff'
git -C 'C:/Users/D/Documents/mavis-collider-pane' diff -- pubspec.yaml
Write-Output '### Mimo new dart files heads'
foreach ($f in @('lib/features/browser/browser_bus.dart','lib/features/browser/browser_commands.dart','lib/features/nav/module_rail.dart','lib/features/smartgen/services/genie_ai_client.dart','tools/figma_pull.py')) {
  Write-Output ('  --- ' + $f)
  Get-Content -LiteralPath ('C:/Users/D/Documents/collider-source-Mimo/' + $f) -TotalCount 6 | ForEach-Object { Write-Output ('    ' + $_) }
}
Write-Output '### gtoons script diffs (summary)'
git -C 'C:/Users/D/Documents/gtoons' diff --stat -- scripts server.py lib/web/ftoons_engine.js lib/web/ftoons_ui.js lib/web/index.html docs/SPEC_AND_ACTION_TRACKER.md assets/fable_cards_catalog.json
Write-Output '### gtoons untracked scripts'
git -C 'C:/Users/D/Documents/gtoons' ls-files --others --exclude-standard -- scripts
Write-Output '### gauntlet + collider_unified_7423 git dirs'
foreach ($d in @('C:/Users/D/Documents/gauntlet','C:/Users/D/Documents/collider_unified_7423','C:/Users/D/Documents/collider_flutter_GEMINI_8922')) {
  Write-Output ('  ' + $d + ' commits=' + (git -C $d rev-list --count HEAD 2>$null))
}
