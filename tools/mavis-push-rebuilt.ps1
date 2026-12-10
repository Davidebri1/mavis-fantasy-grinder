$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
$NL=[string][char]10
$tip=(Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-rebuilt-tip.txt' -Raw).Trim()
Write-Output ('rebuilt tip = ' + $tip)
Write-Output ''
Write-Output '=== update local refs to the rebuilt chain (no history deleted: old commits stay as backup refs) ==='
foreach($pair in @(@('85a8f0c','a94f3f0f'),@('dbb4007','32166300'),@('1f2c15c','70a8c4a0'))){ }
$map=@{ 'main'='a94f3f0f'; 'feature/mavis-memex-dropin'='70a8c4a0'; 'closeout/20261210-collider-source-main-preserved'='70a8c4a0' }
foreach($br in $map.Keys){
  $target=$map[$br]
  $cur=(& git -C $m rev-parse $br 2>$null)
  if($cur -and $cur.Trim().Substring(0,8) -eq $target){ Write-Output ('   ' + $br + ' already at rebuilt tip'); continue }
  & git -C $m branch -f $br $target 2>&1 | Out-Null
  if($LASTEXITCODE -eq 0){ Write-Output ('   ' + $br + ' -> ' + $target + ' (was ' + $(if($cur){$cur.Trim().Substring(0,8)}else{'none'}) + ')') }
}
Write-Output ''
Write-Output '=== keep the pre-rebuild chain as a local backup ref (nothing deleted) ==='
& git -C $m branch closeout/20261210-memo-pre-secret-scrub 1f2c15c 2>&1 | Out-Null
Write-Output ('   backup branch created: ' + (& git -C $m rev-parse --short closeout/20261210-memo-pre-secret-scrub 2>$null))
Write-Output ''
Write-Output '=== push the preservation branch ==='
$out=@(& git -C $m push origin 'closeout/20261210-collider-source-main-preserved:refs/heads/closeout/20261210-collider-source-main-preserved' 2>&1)
Write-Output ('exit=' + $LASTEXITCODE)
$out | Select-Object -First 8
Write-Output ''
Write-Output '=== also push the memex dropin branch (it is the current work) ==='
$out2=@(& git -C $m push origin 'feature/mavis-memex-dropin:refs/heads/feature/mavis-memex-dropin' 2>&1)
Write-Output ('exit=' + $LASTEXITCODE)
$out2 | Select-Object -First 8
Write-Output ''
Write-Output '=== verify remote state ==='
& git -C $m fetch origin 2>&1 | Out-Null
& git -C $m branch -r --list 'origin/closeout/20261210-collider-source-main-preserved' 'origin/feature/mavis-memex-dropin' 'origin/main'
Write-Output '-- origin/main tip (premium fix should be in it) --'
& git -C $m log --oneline -2 origin/main
& git -C $m merge-base --is-ancestor fix/premium-market-phone-layout origin/main
Write-Output ('   fix IS ancestor of origin/main: exit=' + $LASTEXITCODE)