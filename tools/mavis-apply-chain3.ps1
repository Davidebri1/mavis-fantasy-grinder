$ErrorActionPreference='Stop'
$m='C:\Users\D\mavis-outlier'
$map=Get-Content "$m\tools\mavis-chain3-map.json" -Raw | ConvertFrom-Json
$newFeature=$map.'a95486878f6167d8a76518bdb570b4bd4c109b3a'
$newMain=$map.'1478288449b56fdeb18b182fc38919f99de0a4af'
$curFeature=(& git -C $m rev-parse refs/heads/feature/flow-collider-themes-batch1).Trim()
$curMain=(& git -C $m rev-parse refs/heads/main).Trim()
Write-Output ('cur feature = ' + $curFeature.Substring(0,8) + '  new = ' + $newFeature.Substring(0,8))
Write-Output ('cur main    = ' + $curMain.Substring(0,8) + '  new = ' + $newMain.Substring(0,8))
& git -C $m update-ref refs/heads/feature/flow-collider-themes-batch1 $newFeature $curFeature
Write-Output ('feature update exit=' + $LASTEXITCODE)
& git -C $m update-ref refs/heads/main $newMain $curMain
Write-Output ('main update exit=' + $LASTEXITCODE)
Write-Output '--- tips ---'
git -C $m log --oneline -3 feature/flow-collider-themes-batch1
git -C $m log --oneline -3 main
Write-Output '--- preservation branch ---'
git -C $m branch --list 'closeout/*'