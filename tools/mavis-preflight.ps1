
$ErrorActionPreference='Continue'
function H($t){ Write-Output ("=== " + $t + " ===") }

H "mavis-outlier main worktree status (first 40)"
& git -C 'C:\Users\D\mavis-outlier' status --porcelain | Select-Object -First 40
H "mavis-outlier branch + worktrees"
& git -C 'C:\Users\D\mavis-outlier' rev-parse --abbrev-ref HEAD
& git -C 'C:\Users\D\mavis-outlier' worktree list

H "dev/ files in HEAD - count and total size"
$list = & git -C 'C:\Users\D\mavis-outlier' ls-tree -r --long HEAD -- dev/
Write-Output ("files: " + $list.Count)
$sum = 0
foreach($l in $list){ $x = ($l -split '\s+'); if($x.Count -ge 4){ $sz = $x[3]; if($sz -match '^\d+$'){ $sum += [int64]$sz } } }
Write-Output ("bytes: " + $sum)

H "frontend/react deletions in mavis-outlier"
& git -C 'C:\Users\D\mavis-outlier' status --porcelain -- frontend/react | Select-Object -First 20

H "ARGON_8474: is artifacts/mavis-collider-6420 tracked?"
& git -C 'C:\Users\D\Documents\collider_flutter_ARGON_8474' ls-files -- artifacts/mavis-collider-6420 | Select-Object -First 5
Write-Output "--- status of that path ---"
& git -C 'C:\Users\D\Documents\collider_flutter_ARGON_8474' status --porcelain -- artifacts/mavis-collider-6420 | Select-Object -First 5

H "premium-market worktree: status"
& git -C 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone' status --porcelain | Select-Object -First 40
H "premium-market: branch"
& git -C 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone' rev-parse --abbrev-ref HEAD
& git -C 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone' log --oneline -3
H "premium-market: gitignore?"
Get-Content 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\.gitignore' -ErrorAction SilentlyContinue
H "premium-market: newest 12 files by mtime (excl .git)"
Get-ChildItem 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone' -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\.git\\' -and $_.FullName -notmatch '\\build\\' } | Sort-Object LastWriteTime -Descending | Select-Object -First 12 LastWriteTime,Length,FullName | Format-Table -AutoSize | Out-String -Width 200
