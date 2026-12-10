
$ErrorActionPreference='Continue'
function Section([string]$t){ Write-Output ("=== " + $t + " ===") }

Section "ARGON_8474 worktree branches (living_stardust deleted in 3)"
foreach($w in @('argon-port-argon','argon-port-flash','argon-port-gemini','flash41923')){
  $p = "C:\Users\D\Documents\collider_source_builds\$w"
  Write-Output ("-- " + $w + "  branch=" + (& git -C $p rev-parse --abbrev-ref HEAD))
  & git -C $p log --oneline -3 2>$null
}
Section "history of living_stardust_overlay.dart in ARGON_8474"
& git -C 'C:\Users\D\Documents\collider_flutter_ARGON_8474' log --oneline --all -- lib/core/theme/living_stardust_overlay.dart | Select-Object -First 8
Section "do other branches still carry dev/ ? (ARGON_8474)"
& git -C 'C:\Users\D\Documents\collider_flutter_ARGON_8474' branch -a --list | Select-Object -First 25
Write-Output "-- ls-tree dev/ on origin/main --"
& git -C 'C:\Users\D\Documents\collider_flutter_ARGON_8474' ls-tree --name-only origin/main -- dev/ 2>$null

Section "mavis-outlier: is dev/ referenced by tracked files still on disk?"
& git -C 'C:\Users\D\mavis-outlier' grep -n -F -- 'dev/' -- frontend/react/scripts/mavis-projection-evaluation.mjs 2>$null | Select-Object -First 5
Section "mavis-outlier: recent commits touching dev/"
& git -C 'C:\Users\D\mavis-outlier' log --oneline --all -8 -- dev/ 2>$null
Section "mavis-outlier: branch list"
& git -C 'C:\Users\D\mavis-outlier' branch -a --list
Section "mavis-outlier: upstream + ahead/behind"
& git -C 'C:\Users\D\mavis-outlier' rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>&1
& git -C 'C:\Users\D\mavis-outlier' rev-list --left-right --count '@{u}...HEAD' 2>&1

Section "premium-market: still being written? (files newer than 06:31:30)"
Get-ChildItem 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone' -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\.git\\' -and $_.LastWriteTime -gt (Get-Date '2026-12-10 06:31:30') } | Select-Object -First 15 LastWriteTime,FullName | Format-Table -AutoSize | Out-String -Width 200
Write-Output ("NOW: " + (Get-Date -Format 'HH:mm:ss'))
