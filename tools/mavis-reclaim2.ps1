
$ErrorActionPreference='SilentlyContinue'
$before = (Get-PSDrive C).Free
$cacheNames = @('Cache','Code Cache','GPUCache','DawnGraphiteCache','DawnWebGPUCache','GrShaderCache','ShaderCache','Media Cache','component_crx_cache','optimization_guide_model_store','CacheStorage')
$roots = @(
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\artifacts\qa\.chrome-preview-405',
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\.chrome-measure',
 'C:\Users\D\Documents\gauntlet\.tmp_chrome_profile2'
)
$targets = New-Object System.Collections.ArrayList
foreach($root in $roots){
  if(-not (Test-Path -LiteralPath $root)){ continue }
  Get-ChildItem -LiteralPath $root -Recurse -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $cacheNames -contains $_.Name } | ForEach-Object { [void]$targets.Add($_.FullName) }
}
foreach($t in $targets){
  $sz=0; Get-ChildItem -LiteralPath $t -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object { $sz += $_.Length }
  if($sz -gt 0){ Remove-Item -LiteralPath $t -Recurse -Force -ErrorAction SilentlyContinue }
}
$after = (Get-PSDrive C).Free
Write-Output ("CACHE_TARGETS: " + $targets.Count)
Write-Output ("FREED_MB: " + [math]::Round(($after-$before)/1MB,1))
Write-Output ("FREE_NOW_MB: " + [math]::Round($after/1MB,1))
