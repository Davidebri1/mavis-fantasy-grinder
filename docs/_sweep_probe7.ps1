$ErrorActionPreference='SilentlyContinue'
Write-Output '### exact free bytes'
Get-PSDrive -PSProvider FileSystem | ForEach-Object { Write-Output ('  ' + $_.Name + ' freeBytes=' + $_.Free) }
Write-Output '### Mimo untracked lib/tools files'
git -C 'C:/Users/D/Documents/collider-source-Mimo' ls-files --others --exclude-standard -- lib tools assets
Write-Output '### CLAUDE ARGON dev top-level files only'
git -C 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON' ls-files --others --exclude-standard -- dev | Where-Object { ($_ -split '/').Count -eq 2 } 
Write-Output '### CLAUDE ARGON dev/github_docs'
git -C 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON' ls-files --others --exclude-standard -- dev/github_docs
Write-Output '### gtoons modified png total size'
$m = @(git -C 'C:/Users/D/Documents/gtoons' diff --name-only | Where-Object { $_ -match '\.(png|jpg)$' })
$s = 0
foreach ($f in $m) { $i = Get-Item -LiteralPath (Join-Path 'C:/Users/D/Documents/gtoons' $f) -ErrorAction SilentlyContinue; if ($i) { $s += $i.Length } }
Write-Output ('  modified image files=' + $m.Count + ' MB=' + [math]::Round($s/1MB,1))
Write-Output '### gtoons untracked size by group'
foreach ($g in @('assets/fable_cards','lib/web/assets/classic_cards','lib/web/assets/fable_cards','scripts')) {
  $fs = @(git -C 'C:/Users/D/Documents/gtoons' ls-files --others --exclude-standard -- $g)
  $t = 0
  foreach ($f in $fs) { $i = Get-Item -LiteralPath (Join-Path 'C:/Users/D/Documents/gtoons' $f) -ErrorAction SilentlyContinue; if ($i) { $t += $i.Length } }
  Write-Output ('  ' + $g + ' files=' + $fs.Count + ' MB=' + [math]::Round($t/1MB,1))
}
Write-Output '### OCT25 vs flash: docs dir presence'
foreach ($d in @('C:/Users/D/Documents/collider_flutter_OCT25_HIGHLIGHT_41923','C:/Users/D/Documents/collider_source_builds/flash41923')) {
  Write-Output ('  ' + $d)
  Write-Output ('    docs exists=' + (Test-Path (Join-Path $d 'docs')) + ' assets/fonts=' + (Test-Path (Join-Path $d 'assets/fonts')) + ' web=' + (Test-Path (Join-Path $d 'web')))
  Write-Output ('    dart_tool=' + (Test-Path (Join-Path $d '.dart_tool')))
}
Write-Output '### OCT25 untracked non-docs'
git -C 'C:/Users/D/Documents/collider_flutter_OCT25_HIGHLIGHT_41923' ls-files --others --exclude-standard | Where-Object { $_ -notlike 'docs/*' }
Write-Output '### flash41923 untracked'
git -C 'C:/Users/D/Documents/collider_source_builds/flash41923' ls-files --others --exclude-standard
