
$ErrorActionPreference = 'Continue'
$docs = 'C:\Users\D\Documents'
$trees = @(
 'collider-source-Mimo','collider_flutter_ARGON_8474','The_Seer_GPT6','glm533flash-collider-files',
 'collider_flutter__CLAUDE_live-models-consensus_20260927','mavis-collider-6420','glm533flash-collider',
 'collider_crouton_alpha','mavis-collider-pane','collider_flutter_CLAUDE_20261020','collider_flutter_ARGON_6420',
 'collider_unified_7423','The_Seer','collider_flutter_OCT25_HIGHLIGHT_41923','collider_flutter_CLAUDE ARGON',
 'collider_flutter_ARGON_8474_CROUTON_ALPHA','Collider_row21','Bunny',
 'collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023','collider_flutter__COS_release_20260929',
 'collider_commandcode','collider-source_v9_2_0','Aletheia','collider_flutter_premium_theme_market',
 'collider_flutter_FLASH_5180','Collider Flutter - Vision OS Unified Build - WORKING COPY - from collider_flutter_premium_theme_market (Sept 23) - started 2026-09-24'
)
$out = foreach ($t in $trees) {
  $d = Join-Path $docs $t
  if (-not (Test-Path $d)) { [pscustomobject]@{ tree=$t; exists=$false }; continue }
  $ps = Join-Path $d 'pubspec.yaml'
  $txt = if (Test-Path $ps) { Get-Content $ps -Raw } else { '' }
  function g($k) { ([regex]::Match($txt, "(?m)^  $k\s*:\s*(.+)$")).Groups[1].Value.Trim() }
  $hasGit = Test-Path (Join-Path $d '.git')
  $branch = ''; $remote = ''; $dirty = -1; $hasHead = $false
  if ($hasGit) {
    $branch = (& git -C $d rev-parse --abbrev-ref HEAD 2>&1 | Out-String).Trim()
    $remote = (& git -C $d remote 2>&1 | Out-String).Trim() -replace '\s+',' '
    $dirty = @(& git -C $d status --porcelain 2>&1 | Where-Object { $_ -notmatch 'fatal:' }).Count
    $hasHead = ((& git -C $d rev-parse --verify HEAD 2>&1 | Out-String) -notmatch 'fatal')
  }
  [pscustomobject]@{
    tree=$t; exists=$true; git=$hasGit; hasHead=$hasHead; branch=$branch; dirty=$dirty; remotes=$remote
    intl=(g 'intl'); file_picker=(g 'file_picker'); provider=(g 'provider')
    material_ui=(g 'material_ui'); cupertino_ui=(g 'cupertino_ui')
    fl=(g 'flutter_localizations'); memex=(g 'memex')
    analysis=(Test-Path (Join-Path $d 'analysis_options.yaml'))
    webdir=(Test-Path (Join-Path $d 'web'))
    smartgen=(Test-Path (Join-Path $d 'lib\features\smartgen'))
    thirdparty=(Test-Path (Join-Path $d 'third_party'))
    publock=(Test-Path (Join-Path $d 'pubspec.lock'))
  }
}
$out | ConvertTo-Json -Depth 3
