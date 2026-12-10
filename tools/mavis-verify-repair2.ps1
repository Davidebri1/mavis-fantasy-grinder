$ErrorActionPreference='SilentlyContinue'
$m='C:\Users\D\Documents\collider-source-Mimo'
$path='third_party/memex/lib/data/services/gemini_auth_service.dart'
$good='a779ee77dab35bb80eb6e2413727d12420def01e'
$bad='82de620bda385a89a19d9795feb6421a6bbeb0af'
$names = git -C $m for-each-ref --format='%(refname:short)' refs/remotes/origin 2>$null
$good_c=0; $bad_c=0; $na=0; $badlist=@()
foreach ($b in $names) {
  if (-not $b -or $b -eq 'origin/HEAD') { continue }
  $blob = (git -C $m rev-parse ($b + ':' + $path) 2>$null | Out-String).Trim()
  if (-not $blob) { $na++; continue }
  if ($blob -eq $good) { $good_c++ } elseif ($blob -eq $bad) { $bad_c++; $badlist += $b } else { $na++ }
}
Write-Output ("good=" + $good_c + " bytedump=" + $bad_c + " other/absent=" + $na)
$badlist | ForEach-Object { Write-Output ("  BYTEDUMP: " + $_) }
Write-Output ('origin/main sha: ' + ((git -C $m rev-parse origin/main 2>$null) | Out-String).Trim())
Write-Output ('origin/main blob: ' + ((git -C $m rev-parse ('origin/main:' + $path) 2>$null) | Out-String).Trim())
Write-Output ('ls-remote main: ' + ((git -C $m ls-remote origin main 2>$null) | Out-String).Trim())
