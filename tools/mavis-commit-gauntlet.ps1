$ErrorActionPreference='Continue'
$g='C:\Users\D\Documents\gauntlet'
$out=@(git -C $g commit -m 'closeout 2026-12-10: gauntlet Collider build tree, gallery and image tooling' 2>&1)
Write-Output ('commit exit=' + $LASTEXITCODE)
$out | Select-Object -Last 3 | ForEach-Object { Write-Output ('   ' + $_.ToString().Trim()) }
Write-Output ('HEAD: ' + ((& git -C $g rev-parse HEAD) -join ''))
Write-Output ('remaining dirty: ' + (@(git -C $g status --porcelain).Count))
Write-Output '--- push_8474_clean_v3 ---'
$p='C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3'
Write-Output ('branch: ' + ((& git -C $p symbolic-ref --short HEAD 2>$null) -join ''))
Write-Output ('remotes: ' + ((@(git -C $p remote)) -join ','))
Write-Output ('HEAD: ' + ((& git -C $p rev-parse HEAD) -join ''))
Write-Output ('dirty: ' + (@(git -C $p status --porcelain).Count))
git -C $p status --porcelain | ForEach-Object { Write-Output ('   ' + $_) }