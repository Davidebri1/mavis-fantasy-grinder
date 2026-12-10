$ErrorActionPreference='SilentlyContinue'
$p='C:\Users\D\mavis-outlier'
'=== docs mentioning dev/ removal or cleanup ==='
Select-String -Path ($p+'\docs\*.md'),($p+'\docs\disk-audit\*.md'),($p+'\RUNBOOK.md'),($p+'\CHANGELOG.md') -Pattern 'dev/','dev scripts','deleted','removed','cleanup' -ErrorAction SilentlyContinue | Select-Object -First 25 | ForEach-Object { (Split-Path $_.Path -Leaf) + ':' + $_.LineNumber + ': ' + $_.Line.Trim() }
'=== any branch that DELETED dev files in a commit ==='
& git -C $p log --all --oneline --diff-filter=D -- 'dev/' | Select-Object -First 10 | Out-String
'=== reflog ==='
& git -C $p reflog --date=short | Select-Object -First 12 | Out-String
'=== were the 3 frontend files deleted, and do they exist in sibling clone HEAD? ==='
foreach($f in @('frontend/react/scripts/mavis-verify-disclosure.mjs','frontend/react/src/assets/dk-showdown-jax-bal.json','frontend/react/src/lib/mavis-sample.ts')){
  $inMimo = (& git -C $p ls-tree -r --name-only HEAD $f)
  $inFG = (& git -C 'C:\Users\D\Documents\mavis-fantasy-grinder' ls-tree -r --name-only HEAD $f)
  $onDisk = Test-Path (Join-Path $p $f)
  Write-Output ('  ' + $f + ' | in mavis-outlier HEAD=' + [bool]$inMimo + ' | in fantasy-grinder HEAD=' + [bool]$inFG + ' | on disk=' + $onDisk)
}
'=== git status of mavis-outlier: are deletions staged or unstaged? ==='
& git -C $p diff --cached --name-status | Select-Object -First 8 | Out-String
& git -C $p status --porcelain | Select-String '^ D' | Select-Object -First 3 | Out-String