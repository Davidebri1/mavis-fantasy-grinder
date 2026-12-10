
$ErrorActionPreference='Stop'
$ua='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36'
$dir='c:\users\d\mavis-outlier\.worktrees\feature\mavis-dreamtop-teaser-site\site\src\assets\fonts'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
function Get-Faces($query){
  $css = (Invoke-WebRequest -Uri ('https://fonts.googleapis.com/css2?family=' + $query + '&display=swap') -UseBasicParsing -Headers @{ 'User-Agent' = $ua }).Content
  $rx = [regex]'(?s)/\*\s*(?<label>[a-z\-]+)\s*\*/\s*@font-face\s*\{(?<block>[^}]*)\}'
  foreach ($m in $rx.Matches($css)) {
    $block = $m.Groups['block'].Value
    $url = [regex]::Match($block, 'url\((?<u>https://[^)]+\.woff2)\)').Groups['u'].Value
    $style = [regex]::Match($block, 'font-style:\s*(?<s>\w+)').Groups['s'].Value
    $range = [regex]::Match($block, 'unicode-range:\s*(?<r>[^;]+)').Groups['r'].Value
    [pscustomobject]@{ Label=$m.Groups['label'].Value; Url=$url; Style=$style; Range=$range }
  }
}
$is = Get-Faces 'Instrument+Serif:ital,wght@0,400;1,400'
foreach ($f in $is) {
  if ($f.Label -eq 'latin' -and $f.Style -eq 'normal') { Invoke-WebRequest -Uri $f.Url -OutFile (Join-Path $dir 'instrument-serif-regular.woff2') -UseBasicParsing }
  if ($f.Label -eq 'latin' -and $f.Style -eq 'italic') { Invoke-WebRequest -Uri $f.Url -OutFile (Join-Path $dir 'instrument-serif-italic.woff2') -UseBasicParsing }
}
$sg = Get-Faces 'Space+Grotesk:wght@300..700'
foreach ($f in $sg) {
  if ($f.Label -eq 'latin') { Invoke-WebRequest -Uri $f.Url -OutFile (Join-Path $dir 'space-grotesk.woff2') -UseBasicParsing }
  if ($f.Label -eq 'latin-ext') { Invoke-WebRequest -Uri $f.Url -OutFile (Join-Path $dir 'space-grotesk-ext.woff2') -UseBasicParsing }
}
Get-ChildItem $dir | ForEach-Object { Write-Output ($_.Name + ' ' + $_.Length) }
