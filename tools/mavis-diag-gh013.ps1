
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== full GH013 error detail ==="
$out = & git -C $m push --dry-run origin "main:refs/heads/closeout/20261210-collider-source-main-preserved" 2>&1
$out | Select-Object -First 25
Write-Output ""
Write-Output "=== which files in 85a8f0c trigger it? test a small subset ==="
Write-Output "-- try pushing only third_party/memex tree via a temp branch --"
Write-Output ""
Write-Output "=== local Mimo main vs origin/main NOW ==="
& git -C $m fetch origin 2>&1 | Out-Null
& git -C $m rev-parse origin/main
& git -C $m rev-parse main
& git -C $m rev-list --left-right --count origin/main...main
Write-Output "-- unique local commits --"
& git -C $m log --oneline origin/main..main
Write-Output "-- preserved on remote? --"
foreach($sha in @('9b05972','df0cf2b','e6dc6da','85a8f0c')){
  $r=@(& git -C $m branch -r --contains $sha 2>$null)
  Write-Output ("   " + $sha + " -> " + $(if($r.Count){($r -join ' ')}else{'NOT ON REMOTE'}))
}
Write-Output "-- is the WORKING TREE clean now? --"
& git -C $m status --porcelain | Select-Object -First 6
Write-Output ("   dirty entries: " + @(& git -C $m status --porcelain).Count)
