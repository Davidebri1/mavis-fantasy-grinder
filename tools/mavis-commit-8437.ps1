$ErrorActionPreference='Continue'
$c='C:\Users\D\Documents\Codex\2026-12-07\how-can-you-help-me-what\work\Collider-8437'
$out=@(git -C $c commit -m 'closeout 2026-12-10: Collider 8437 unification session - app source, assets, docs and tests' 2>&1)
Write-Output ('commit exit=' + $LASTEXITCODE)
$out | Select-Object -Last 3 | ForEach-Object { Write-Output ('   ' + $_.ToString().Trim()) }
Write-Output ('HEAD: ' + ((& git -C $c rev-parse HEAD) -join ''))
Write-Output ('remaining dirty: ' + (@(git -C $c status --porcelain).Count))
Write-Output '--- gauntlet ---'
$g='C:\Users\D\Documents\gauntlet'
Write-Output ('branch: ' + ((& git -C $g symbolic-ref --short HEAD 2>$null) -join ''))
Write-Output ('remotes: ' + ((@(git -C $g remote)) -join ','))
$u=@(git -C $g ls-files --others --exclude-standard)
Write-Output ('untracked: ' + $u.Count)
$u | ForEach-Object { ($_ -split '/')[0] } | Sort-Object -Unique | Select-Object -First 15 | ForEach-Object { Write-Output ('   ' + $_) }