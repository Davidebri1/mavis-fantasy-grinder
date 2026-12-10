$ErrorActionPreference='SilentlyContinue'
$repos = @(
 'C:/Users/D/Documents/collider COS gauntlet',
 'C:/Users/D/Documents/collider_flutter__CLAUDE_live-models-consensus_20260927',
 'C:/Users/D/Documents/collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023',
 'C:/Users/D/Documents/collider_flutter_ARGON_6420',
 'C:/Users/D/Documents/collider_flutter_ARGON_8474',
 'C:/Users/D/Documents/collider_flutter_ARGON_8474_CROUTON_ALPHA',
 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON',
 'C:/Users/D/Documents/collider_flutter_ARGON_8474/artifacts/mavis-collider-6420',
 'C:/Users/D/Documents/collider_source_builds/flash41923',
 'C:/Users/D/Documents/collider_source_builds/argon-port-argon',
 'C:/Users/D/Documents/collider_source_builds/argon-port-flash',
 'C:/Users/D/Documents/collider_source_builds/argon-port-gemini',
 'C:/Users/D/Documents/mavis-collider-pane',
 'C:/Users/D/Documents/mavis-collider-6420',
 'C:/Users/D/Documents/mavis-flutter-app-cloud-workspace-2026-12-07/mavis',
 'C:/Users/D/Documents/collider-source-Mimo',
 'C:/Users/D/Documents/collider-source-Mimo/.worktrees/premium-market-phone',
 'C:/Users/D/Documents/collider-source_v9_2_0',
 'C:/Users/D/Documents/collider_source_builds/live_916h',
 'C:/Users/D/Documents/collider_source_builds/restore_live',
 'C:/Users/D/Documents/collider_source_builds/gh_main_9d86',
 'C:/Users/D/Documents/collider_source_builds/gh_main_keyless',
 'C:/Users/D/Documents/collider_source_builds/gh_v920o1',
 'C:/Users/D/Documents/gtoons',
 'C:/Users/D/Documents/The_Seer_GPT6',
 'C:/Users/D/Documents/glm533flash-collider',
 'C:/Users/D/Documents/glm533flash-collider-files',
 'C:/Users/D/Documents/collider_flutter_raycast/Collider_source_v8.4'
)
$pat = '(?i)(sk-[A-Za-z0-9_-]{16,}|ghp_[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{25,}|xox[baprs]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|eyJ[A-Za-z0-9_-]{10,}.[A-Za-z0-9_-]{10,}.)'
foreach ($p in $repos) {
  if (-not (Test-Path -LiteralPath $p)) { continue }
  Write-Output ("===== " + $p)
  $names = @(git -C $p diff --name-only 2>$null) + @(git -C $p ls-files --others --exclude-standard 2>$null)
  $names = $names | Where-Object { $_ -and $_ -notmatch '(?i).(png|jpg|jpeg|gif|ttf|woff2?|exe|dll|so|pdf|zip|mp4)$' } | Select-Object -Unique
  $hits = 0
  foreach ($n in $names) {
    $f = Join-Path $p $n
    if (-not (Test-Path -LiteralPath $f)) { continue }
    $fi = Get-Item -LiteralPath $f -ErrorAction SilentlyContinue
    if (-not $fi -or $fi.PSIsContainer -or $fi.Length -gt 4000000) { continue }
    try {
      $txt = Get-Content -LiteralPath $f -Raw -ErrorAction SilentlyContinue
      if ($txt -match $pat) {
        $ms = [regex]::Matches($txt, $pat)
        foreach ($m in $ms) { Write-Output ("   HIT " + $n + " :: " + $m.Value.Substring(0, [Math]::Min(24, $m.Value.Length))); $hits++ }
      }
    } catch {}
  }
  if ($hits -eq 0) { Write-Output '   (no secret-shaped strings)' }
}
