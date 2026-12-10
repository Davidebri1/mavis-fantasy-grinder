
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== does origin/main pubspec already reference third_party/memex? ==="
& git -C $m show origin/main:pubspec.yaml 2>$null | Select-String -Pattern 'memex' -Context 1,1 | Select-Object -First 6
Write-Output ""
Write-Output "=== origin/main .gitignore ==="
& git -C $m show origin/main:.gitignore 2>$null
Write-Output ""
Write-Output "=== broad secret-pattern scan of the whole third_party tree at 85a8f0c ==="
$files = @(& git -C $m ls-tree -r --name-only 85a8f0c -- third_party 2>$null)
$pat = 'GOCSPX-[A-Za-z0-9_-]{10,}|sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|xox[baprs]-[A-Za-z0-9-]{10,}|glpat-[A-Za-z0-9_-]{16,}|npm_[A-Za-z0-9]{30,}|ya29\.[A-Za-z0-9_-]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY-----'
$hits=@()
foreach($f in $files){
  $c = & git -C $m show "85a8f0c:$($f)" 2>$null
  if(-not $c){ continue }
  $mm = @($c | Select-String -Pattern $pat)
  if($mm.Count -gt 0){ $hits += [pscustomobject]@{ f=$f; n=$mm.Count } }
}
foreach($h in $hits){ Write-Output ("  " + $h.f + "  (" + $h.n + " lines)") }
Write-Output ("TOTAL flagged files in third_party: " + $hits.Count)
Write-Output ""
Write-Output "=== also scan the rest of 85a8f0c (non-third_party files) ==="
$rest = @(& git -C $m show --name-only --pretty=format:'' 85a8f0c 2>$null | Where-Object { $_ -and $_ -notlike 'third_party/*' })
foreach($f in $rest){
  $c = & git -C $m show "85a8f0c:$($f)" 2>$null
  if(-not $c){ continue }
  $mm = @($c | Select-String -Pattern $pat)
  if($mm.Count -gt 0){ Write-Output ("  " + $f + " (" + $mm.Count + " lines)") }
}
