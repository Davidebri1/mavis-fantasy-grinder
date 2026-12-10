$ErrorActionPreference='SilentlyContinue'
Write-Output '### MIMO push error (full)'
$o = & git -C 'C:/Users/D/Documents/collider-source-Mimo' push --dry-run origin 'HEAD:refs/heads/sweep-probe-x' 2>&1
Write-Output ('exit=' + $LASTEXITCODE)
$o | ForEach-Object { Write-Output ('  ' + $_) }
Write-Output '### collider-crouton_alpha neworigin dry run'
$o = & git -C 'C:/Users/D/Documents/collider_crouton_alpha' push --dry-run neworigin crouton-alpha 2>&1
Write-Output ('exit=' + $LASTEXITCODE)
$o | Select-Object -First 5 | ForEach-Object { Write-Output ('  ' + $_) }
Write-Output '### The_Seer_GPT6 local-path origin dry run'
$o = & git -C 'C:/Users/D/Documents/The_Seer_GPT6' push --dry-run origin session-8240-gpt6-wallpaper 2>&1
Write-Output ('exit=' + $LASTEXITCODE)
$o | Select-Object -First 5 | ForEach-Object { Write-Output ('  ' + $_) }
Write-Output '### mavis-collider-6420 local-path origin dry run'
$o = & git -C 'C:/Users/D/Documents/mavis-collider-6420' push --dry-run origin hydrogen-6426 2>&1
Write-Output ('exit=' + $LASTEXITCODE)
$o | Select-Object -First 5 | ForEach-Object { Write-Output ('  ' + $_) }
Write-Output '### EOL-only file detection'
$TAB = [char]9
foreach ($p in @('C:/Users/D/Documents/collider_flutter_ARGON_8474/artifacts/mavis-collider-6420','C:/Users/D/Documents/collider_flutter_CLAUDE ARGON','C:/Users/D/Documents/collider_flutter_ARGON_8474_CROUTON_ALPHA','C:/Users/D/Documents/collider_flutter__CLAUDE_live-models-consensus_20260927','C:/Users/D/Documents/collider_flutter_OCT25_HIGHLIGHT_41923')) {
  Write-Output ('  --- ' + $p)
  $norm = @{}
  git -C $p diff --numstat 2>$null | ForEach-Object { $f = $_.Split($TAB); if ($f.Count -ge 3) { $norm[$f[2]] = ($f[0] + '/' + $f[1]) } }
  $ign = @{}
  git -C $p diff --numstat --ignore-cr-at-eol 2>$null | ForEach-Object { $f = $_.Split($TAB); if ($f.Count -ge 3) { $ign[$f[2]] = ($f[0] + '/' + $f[1]) } }
  foreach ($k in ($norm.Keys | Sort-Object)) { $n = $norm[$k]; $g = $ign[$k]; if ($n -ne $g) { Write-Output ('    EOL-affected ' + $k + ' normal=' + $n + ' ignoringEOL=' + $g) } }
}
Write-Output '### ignore checks'
foreach ($t in @(
 @('C:/Users/D/Documents/collider_flutter_CLAUDE ARGON','dev/shots_github_main/x.png'),
 @('C:/Users/D/Documents/collider_flutter_CLAUDE ARGON','dev/review/index.html'),
 @('C:/Users/D/Documents/collider_flutter_CLAUDE ARGON','dev/github_docs/BRANCH-REVIEW.md'),
 @('C:/Users/D/Documents/gtoons','lib/web/assets/classic_cards/jellystone-park@2x.png'),
 @('C:/Users/D/Documents/collider_flutter__CLAUDE_live-models-consensus_20260927','lib/core/voice/voice.dart')
)) {
  $r = & git -C $t[0] check-ignore -v $t[1] 2>&1
  Write-Output ('  ' + (Split-Path $t[0] -Leaf) + ' ' + $t[1] + ' -> exit=' + $LASTEXITCODE + ' ' + ($r -join ' '))
}
Write-Output '### gtoons remotes'
git -C 'C:/Users/D/Documents/gtoons' remote -v
Write-Output '### .gitattributes presence'
foreach ($p in @('C:/Users/D/Documents/collider_flutter_ARGON_8474/artifacts/mavis-collider-6420','C:/Users/D/Documents/collider_flutter_CLAUDE ARGON','C:/Users/D/Documents/gtoons','C:/Users/D/Documents/collider-source-Mimo')) { Write-Output ('  ' + $p + ' = ' + (Test-Path (Join-Path $p '.gitattributes'))) }