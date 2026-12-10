$ErrorActionPreference='SilentlyContinue'
Write-Output '### PUSH DRY RUNS'
$tests = @(
 @('C:/Users/D/Documents/collider_flutter_ARGON_8474','github_8474','closeout/base-8474'),
 @('C:/Users/D/Documents/collider_flutter_ARGON_8474','origin','closeout/base-8474'),
 @('C:/Users/D/Documents/collider_flutter_ARGON_6420','origin','hydrogen-6426'),
 @('C:/Users/D/Documents/collider_flutter_CLAUDE ARGON','origin','session-8510-prd5-compliance'),
 @('C:/Users/D/Documents/collider_flutter__CLAUDE_live-models-consensus_20260927','origin','session-8480-opus-high'),
 @('C:/Users/D/Documents/collider-source-Mimo','origin','fix/premium-market-phone-layout'),
 @('C:/Users/D/Documents/gtoons','origin','x')
)
foreach ($t in $tests) {
  $p = $t[0]; $r = $t[1]; $b = $t[2]
  if (-not (Test-Path -LiteralPath $p)) { continue }
  if ($b -eq 'x') { continue }
  $o = & git -C $p push --dry-run $r ("HEAD:refs/heads/" + $b) 2>&1
  Write-Output ('  ' + (Split-Path $p -Leaf) + ' -> ' + $r + ' exit=' + $LASTEXITCODE)
  $o | Select-Object -First 4 | ForEach-Object { Write-Output ('     ' + $_) }
}
Write-Output '### The_Seer_GPT6 gitignore + upstream ff'
git -C 'C:/Users/D/Documents/The_Seer_GPT6' check-ignore -v dev/flutter_cmd_log.txt 2>&1
git -C 'C:/Users/D/Documents/The_Seer_GPT6' log --oneline -1 origin/session-8240-gpt6-wallpaper 2>&1
Write-Output '### FETCH remote mains'
foreach ($p in @('C:/Users/D/Documents/collider_flutter__CLAUDE_live-models-consensus_20260927','C:/Users/D/Documents/collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023','C:/Users/D/Documents/collider_flutter_ARGON_8474_CROUTON_ALPHA','C:/Users/D/Documents/collider_flutter_ARGON_6420','C:/Users/D/Documents/collider-source-Mimo','C:/Users/D/Documents/collider_flutter_ARGON_8474')) {
  git -C $p fetch --quiet 2>&1 | Out-Null
  $om = (git -C $p rev-parse origin/main 2>$null)
  $lm = (git -C $p rev-parse main 2>$null)
  $cur = (git -C $p rev-parse --abbrev-ref HEAD)
  Write-Output ('  ' + (Split-Path $p -Leaf) + ' cur=' + $cur + ' localMain=' + $lm + ' originMain=' + $om)
  if ($om -and $lm -and $om -eq $lm) { Write-Output '     main UNCHANGED vs origin' } else { Write-Output '     main CHANGED vs origin' }
}
