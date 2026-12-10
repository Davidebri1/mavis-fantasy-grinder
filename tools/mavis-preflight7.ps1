
$ErrorActionPreference='Continue'
function Section([string]$t){ Write-Output ("=== " + $t + " ===") }

Section "A. mavis-outlier: do tracked files still reference dev/ files?"
$hits = @(& git -C 'C:\Users\D\mavis-outlier' grep -l -E 'dev/(mavis-|build\.py)' 2>$null)
Write-Output ("tracked files referencing dev/: " + $hits.Count)
$hits | Select-Object -First 8
Write-Output "-- sample refs --"
& git -C 'C:\Users\D\mavis-outlier' grep -n -E 'dev/mavis-[a-z-]+\.(mjs|py)' 2>$null | Select-Object -First 6

Section "B. ARGON_8474_CROUTON_ALPHA: are dev/ files referenced by tracked files?"
$c = 'C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA'
$h2 = @(& git -C $c grep -l -E 'dev/(build\.py|edit_round|cf_phone)' 2>$null)
Write-Output ("hits: " + $h2.Count)
$h2 | Select-Object -First 8
Write-Output "-- README/RUNBOOK mentions of dev/ --"
& git -C $c grep -n -E 'dev/' -- '*.md' 2>$null | Select-Object -First 8

Section "C. gauntlet worktrees: are the 4 deleted dart files referenced?"
$g = 'C:\Users\D\Documents\collider COS gauntlet'
foreach($f in @('lib/features/browser/screens/in_app_browser_sheet.dart','lib/features/files/screens/files_screen.dart','lib/features/market/screens/market_screen.dart')){
  $r = @(& git -C $g grep -l -F -- $f 2>$null)
  Write-Output ("  " + $f + " referenced by " + $r.Count + " tracked files")
}
Write-Output "-- git history: was living_stardust_overlay ever deleted in a commit? --"
& git -C 'C:\Users\D\Documents\collider_flutter_ARGON_8474' log --all --oneline --diff-filter=D -- lib/core/theme/living_stardust_overlay.dart 2>$null | Select-Object -First 5
Write-Output "-- history: in_app_browser_sheet.dart deletions --"
& git -C $g log --all --oneline --diff-filter=D -- lib/features/browser/screens/in_app_browser_sheet.dart 2>$null | Select-Object -First 5

Section "D. Chrome cache reclaimable (cache-type dirs only)"
$caches = @('Cache','Code Cache','GPUCache','DawnGraphiteCache','DawnWebGPUCache','GrShaderCache','ShaderCache','component_crx_cache','optimization_guide_model_store','screen_ai','SODALanguagePacks','WasmTtsEngine','Service Worker','Media Cache','ShaderCache')
$roots = @(
 'C:\Users\D\mavis-outlier\mavis-chrome-alias\UD',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\artifacts\qa\.chrome-preview-405',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\artifacts\qa\.chrome-before',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\artifacts\qa\.chrome-after',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\artifacts\qa\.chrome-after-desktop',
 'C:\Users\D\Documents\gauntlet\.tmp_chrome_profile2'
)
$total=0
foreach($root in $roots){
  if(-not (Test-Path $root)){ continue }
  $sz=0
  Get-ChildItem -LiteralPath $root -Recurse -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $caches -contains $_.Name } | ForEach-Object {
    Get-ChildItem -LiteralPath $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object { $sz += $_.Length }
  }
  Write-Output ("  " + $root + " cache-only = " + [math]::Round($sz/1MB,1) + " MB")
  $total += $sz
}
Write-Output ("RECLAIMABLE_TOTAL_MB = " + [math]::Round($total/1MB,1))
Write-Output ("FREE_NOW_MB = " + [math]::Round((Get-PSDrive C).Free/1MB,1))
