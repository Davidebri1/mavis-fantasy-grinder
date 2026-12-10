
$ErrorActionPreference='SilentlyContinue'
$ProgressPreference='SilentlyContinue'
$before = (Get-PSDrive C).Free

# True cache directories only (regenerable browser cache). Profile identity data
# (Cookies, Login Data, History, Bookmarks, Preferences) is never touched.
$cacheNames = @('Cache','Code Cache','GPUCache','DawnGraphiteCache','DawnWebGPUCache','GrShaderCache','ShaderCache','Media Cache','component_crx_cache','optimization_guide_model_store')
$roots = @(
 'C:\Users\D\mavis-outlier\mavis-chrome-alias\UD',
 'C:\Users\D\mavis-outlier\mavis-chrome-alias\scratch',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\artifacts\qa\.chrome-before',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\artifacts\qa\.chrome-after',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\artifacts\qa\.chrome-after-desktop',
 'C:\Users\D\Documents\gauntlet\.tmp_chrome_profile2'
)
$targets = New-Object System.Collections.ArrayList
foreach($root in $roots){
  if(-not (Test-Path -LiteralPath $root)){ continue }
  Get-ChildItem -LiteralPath $root -Recurse -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $cacheNames -contains $_.Name } | ForEach-Object { [void]$targets.Add($_.FullName) }
}
# Service Worker CacheStorage only (keep the SW registration/script dir)
foreach($root in $roots){
  if(-not (Test-Path -LiteralPath $root)){ continue }
  Get-ChildItem -LiteralPath $root -Recurse -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'CacheStorage' } | ForEach-Object { [void]$targets.Add($_.FullName) }
}
$freed = 0
foreach($t in $targets){
  $sz = 0
  Get-ChildItem -LiteralPath $t -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object { $sz += $_.Length }
  if($sz -gt 0){
    Remove-Item -LiteralPath $t -Recurse -Force -ErrorAction SilentlyContinue
    if(-not (Test-Path -LiteralPath $t)){ $freed += $sz }
  }
}
$after = (Get-PSDrive C).Free
Write-Output ("TARGETS: " + $targets.Count)
Write-Output ("FREED_MB: " + [math]::Round(($after-$before)/1MB,1))
Write-Output ("FREE_BEFORE_MB: " + [math]::Round($before/1MB,1))
Write-Output ("FREE_AFTER_MB: " + [math]::Round($after/1MB,1))
Write-Output ("PROFILE_IDENTITY_INTACT: Cookies=" + (Test-Path -LiteralPath 'C:\Users\D\mavis-outlier\mavis-chrome-alias\UD\Default\Network\Cookies') + " Preferences=" + (Test-Path -LiteralPath 'C:\Users\D\mavis-outlier\mavis-chrome-alias\UD\Default\Preferences'))
