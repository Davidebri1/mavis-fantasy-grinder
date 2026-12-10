
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "--- before ---"
& git -C $m ls-files -s -- .worktrees
# drop the two nested-worktree gitlinks from the index and amend the local (unpushed) commit
& git -C $m rm --cached -q -- '.worktrees/live-wallpaper-resume' '.worktrees/premium-market-phone' 2>&1
& git -C $m commit --amend --no-edit --no-verify 2>&1 | Select-Object -Last 2
# prevent re-adding in future sweeps (local-only, not a tracked file change)
$ex='C:\Users\D\Documents\collider-source-Mimo\.git\info\exclude'
$lines = @(Get-Content $ex -ErrorAction SilentlyContinue)
foreach($l in @('.worktrees/','**/.worktrees/')){ if($lines -notcontains $l){ Add-Content -Path $ex -Value $l -Encoding utf8 } }
Write-Output "--- after ---"
& git -C $m ls-files -s -- .worktrees
& git -C $m show --name-only --pretty=format:'' HEAD | Where-Object { $_ -match 'worktrees' }
Write-Output "--- status ---"
& git -C $m status --porcelain | Select-Object -First 5
Write-Output "--- log ---"
& git -C $m log --oneline -2
