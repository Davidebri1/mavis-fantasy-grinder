$ErrorActionPreference='Stop'
$m='C:\Users\D\mavis-outlier'
$map=Get-Content "$m\tools\mavis-chain2-map.json" -Raw | ConvertFrom-Json
$oldFeature='a95486878f6167d8a76518bdb570b4bd4c109b3a'
$oldMain='1478288449b56fdeb18b182fc38919f99de0a4af'
$newFeature=$map.'a95486878f6167d8a76518bdb570b4bd4c109b3a'
$newMain=$map.'1478288449b56fdeb18b182fc38919f99de0a4af'
Write-Output ('new feature = ' + $newFeature)
Write-Output ('new main    = ' + $newMain)

# preserve the pre-scrub chain locally (never deleted, never force-pushed)
& git -C $m branch closeout/20261210-mavis-outlier-pre-secret-scrub $oldFeature
Write-Output ('preservation branch created: ' + $oldFeature.Substring(0,8))

& git -C $m update-ref refs/heads/feature/flow-collider-themes-batch1 $newFeature $oldFeature
Write-Output ('feature ref updated: ' + $LASTEXITCODE)
& git -C $m update-ref refs/heads/main $newMain $oldMain
Write-Output ('main ref updated: ' + $LASTEXITCODE)

Write-Output '--- resulting tips ---'
git -C $m log --oneline -2 feature/flow-collider-themes-batch1
git -C $m log --oneline -2 main
Write-Output '--- preservation branch still there ---'
git -C $m branch --list 'closeout/*'