
$ErrorActionPreference='Continue'
Write-Output "=== ARGON_8474 credential files: current state ==="
$a='C:\Users\D\Documents\collider_flutter_ARGON_8474'
& git -C $a log --oneline -3
& git -C $a status --porcelain -- tools/collider_config.py web/configurator.html
Write-Output "-- does HEAD version contain keys? --"
$h = @(& git -C $a grep -l -I -E 'sk-[A-Za-z0-9_-]{20,}' HEAD -- tools/collider_config.py web/configurator.html 2>$null)
Write-Output ("   secret files in HEAD: " + $h.Count)
Write-Output "-- is the key in an ANCESTOR (pre-existing) or introduced by my sweep commits? --"
$mySha=@('acb7606','5736726')
foreach($s in $mySha){
  $d = @(& git -C $a diff --name-only "$s^" $s -- tools/collider_config.py web/configurator.html 2>$null)
  Write-Output ("   " + $s + " changed credential files: " + $d.Count)
}
Write-Output "-- when was the key first committed in this repo? --"
& git -C $a log --oneline --all --diff-filter=A -- tools/collider_config.py 2>$null | Select-Object -Last 3
& git -C $a log --oneline --all -S 'sk-' -- tools/collider_config.py 2>$null | Select-Object -Last 3
Write-Output ""
Write-Output "=== is the secret in the PUSHED remote? ==="
& git -C $a fetch github_8474 2>&1 | Select-Object -First 2
$rh = @(& git -C $a grep -l -I -E 'sk-[A-Za-z0-9_-]{20,}' github_8474/main -- tools/collider_config.py 2>$null)
Write-Output ("   secret files on github_8474/main: " + $rh.Count)
Write-Output ""
Write-Output "=== mavis-outlier: is the 101-dirty state mine or a concurrent session? ==="
$mo='C:\Users\D\mavis-outlier'
& git -C $mo status --porcelain | Select-Object -First 8
Write-Output "-- newest file mtimes in mavis-outlier --"
Get-ChildItem $mo -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\.git\\' -and $_.FullName -notmatch 'mavis-chrome-alias' } | Sort-Object LastWriteTime -Descending | Select-Object -First 6 LastWriteTime,Name | Format-Table -AutoSize | Out-String
Write-Output ("NOW: " + (Get-Date -Format 'HH:mm:ss'))
