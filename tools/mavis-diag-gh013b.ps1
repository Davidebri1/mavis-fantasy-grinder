
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== real push attempt, capture ALL output ==="
$out = @(& git -C $m push origin "main:refs/heads/closeout/20261210-collider-source-main-preserved" 2>&1)
Write-Output ("exit=" + $LASTEXITCODE)
$out | ForEach-Object { Write-Output ("  " + $_) }
Write-Output ""
Write-Output "=== scan 85a8f0c for secret-like strings (what push protection flags) ==="
$files = @(& git -C $m show --name-only --pretty=format:'' 85a8f0c 2>$null | Where-Object { $_ })
$hits=@()
foreach($f in $files){
  $c = & git -C $m show "85a8f0c:$($f)" 2>$null
  if(-not $c){ continue }
  $m1 = @($c | Select-String -Pattern 'sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|-----BEGIN [A-Z ]*PRIVATE KEY-----')
  if($m1.Count -gt 0){ $hits += $f }
}
Write-Output ("files with secret-like content: " + $hits.Count)
$hits | Select-Object -First 15
