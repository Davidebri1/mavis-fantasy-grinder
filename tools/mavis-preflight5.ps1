
$ErrorActionPreference='Continue'
function Section([string]$t){ Write-Output ("=== " + $t + " ===") }

Section "git version"
& git --version

Section "gtoons lib/web contents (240MB untracked)"
Get-ChildItem 'C:\Users\D\Documents\gtoons\lib\web' -Force -ErrorAction SilentlyContinue | Select-Object Name,Length,PSIsContainer | Format-Table -AutoSize | Out-String -Width 120
Write-Output "-- .gitignore --"
Get-Content 'C:\Users\D\Documents\gtoons\.gitignore' -ErrorAction SilentlyContinue | Select-Object -First 30

Section "mavis-chrome-alias: is it in use by a running chrome?"
Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" -ErrorAction SilentlyContinue | ForEach-Object { $_.CommandLine } | Where-Object { $_ -match 'mavis-chrome-alias|chrome-alias' } | Select-Object -First 3
Write-Output "-- top level of chrome-alias --"
Get-ChildItem 'C:\Users\D\mavis-outlier\mavis-chrome-alias' -Force -ErrorAction SilentlyContinue | Select-Object Name,Length,PSIsContainer | Format-Table -AutoSize | Out-String -Width 120

Section "nested .git dirs inside in-scope repos (top level only)"
$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json
foreach($r in $repos){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $nested = Get-ChildItem -LiteralPath $p -Directory -Force -ErrorAction SilentlyContinue | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName '.git') }
  if($nested){ foreach($n in $nested){ Write-Output ("  " + $p + " -> " + $n.Name) } }
}

Section "mavis-outlier: full untracked top-level dir sizes (all)"
$un = @(& git -C 'C:\Users\D\mavis-outlier' ls-files --others --exclude-standard 2>$null)
$byTop=@{}
foreach($u in $un){
  $top=($u -split '/')[0]
  if(-not $byTop.ContainsKey($top)){$byTop[$top]=[int64]0}
  $f=Join-Path 'C:\Users\D\mavis-outlier' $u
  try{ if([System.IO.File]::Exists($f)){$byTop[$top]+=(New-Object System.IO.FileInfo($f)).Length} }catch{}
}
foreach($k in ($byTop.Keys | Sort-Object { -$byTop[$_] })){ Write-Output ("  " + $k + " = " + [math]::Round($byTop[$k]/1MB,2) + " MB") }
