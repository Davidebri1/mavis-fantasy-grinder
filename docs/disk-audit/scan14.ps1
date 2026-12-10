
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
Write-Output "=== Chrome: cache-only vs profile ==="
$c = 'C:\Users\D\AppData\Local\Google\Chrome\User Data'
$cacheDirs = Get-ChildItem $c -Directory -Recurse -Depth 3 -Force -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -in @('Cache','Code Cache','GPUCache','Service Worker','Media Cache','DawnCache','GrShaderCache','ShaderCache') }
$jobs=@()
foreach($d in $cacheDirs){ $jobs += Start-Job -ScriptBlock { param($p,$Dest)
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
  [pscustomobject]@{P=$p;B=$b} } -ArgumentList $d.FullName,$Dest }
$r = $jobs | Wait-Job | Receive-Job; $jobs | Remove-Job -Force
$ct = ($r | Measure-Object B -Sum).Sum
'Chrome cache-only total: {0:N1} MB (of {1:N1} MB User Data)' -f ($ct/1MB), ((Get-DirSize $c)/1MB)
Write-Output ""
Write-Output "=== .gemini breakdown ==="
Get-ChildItem 'C:\Users\D\.gemini' -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
Write-Output ""
Write-Output "=== .unsloth / .mavis / .collider-bg-pipeline ==="
foreach($p in @('C:\Users\D\.unsloth','C:\Users\D\.mavis','C:\Users\D\.collider-bg-pipeline')){
  '{0,12:N1} MB | {1}' -f ((Get-DirSize $p)/1MB), $p }
Write-Output ""
Write-Output "=== mp4 total on C: user profile ==="
$vids = Get-ChildItem 'C:\Users\D' -File -Recurse -Force -ErrorAction SilentlyContinue -Depth 5 |
  Where-Object { $_.Extension -in @('.mp4','.mov','.webm','.avi') }
'{0} video files, {1:N1} MB total' -f $vids.Count, ((($vids | Measure-Object Length -Sum).Sum)/1MB)
Write-Output ""
Write-Output "=== F:\Downloads composition ==="
Get-ChildItem 'F:\Downloads' -Force -ErrorAction SilentlyContinue | Select-Object -First 15 | ForEach-Object {
  if($_.PSIsContainer){ '{0,12:N1} MB | {1}' -f ((Get-DirSize $_.FullName)/1MB), $_.FullName }
  else { '{0,12:N1} MB | {1} (file)' -f ($_.Length/1MB), $_.FullName } }
Write-Output 'DONE'
