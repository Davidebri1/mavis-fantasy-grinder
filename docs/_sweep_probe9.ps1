$ErrorActionPreference='SilentlyContinue'
Write-Output '### volumes'
Get-Volume | Where-Object { $_.DriveLetter } | ForEach-Object { Write-Output ('  ' + $_.DriveLetter + ' sizeGB=' + [math]::Round($_.Size/1GB,1) + ' freeGB=' + [math]::Round($_.SizeRemaining/1GB,2) + ' label=' + $_.FileSystemLabel) }
Write-Output '### collider_unified_7423 top level'
Get-ChildItem -LiteralPath 'C:/Users/D/Documents/collider_unified_7423' -Force | ForEach-Object { Write-Output ('  ' + $_.Name) }
Write-Output ('  gitignore:')
Get-Content -LiteralPath 'C:/Users/D/Documents/collider_unified_7423/.gitignore' -ErrorAction SilentlyContinue | ForEach-Object { Write-Output ('    ' + $_) }
$u = @(git -C 'C:/Users/D/Documents/collider_unified_7423' ls-files --others --exclude-standard)
$us = 0
foreach ($f in $u) { $i = Get-Item -LiteralPath (Join-Path 'C:/Users/D/Documents/collider_unified_7423' $f) -ErrorAction SilentlyContinue; if ($i) { $us += $i.Length } }
Write-Output ('  untracked files=' + $u.Count + ' MB=' + [math]::Round($us/1MB,1))
Write-Output '### gauntlet top level'
Get-ChildItem -LiteralPath 'C:/Users/D/Documents/gauntlet' -Force | ForEach-Object { Write-Output ('  ' + $_.Name) }
Write-Output '### ARGON8474 gitignore'
Get-Content -LiteralPath 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.gitignore' -ErrorAction SilentlyContinue | Select-Object -First 30 | ForEach-Object { Write-Output ('  ' + $_) }
Write-Output '### where does port/argon-37418 lineage live (all remotes)'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474' branch -r --contains 8ed714d 2>&1 | Select-Object -First 10
Write-Output '### mavis-collider-pane lineage'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474' branch -r --contains 1299672 2>&1 | Select-Object -First 10
Write-Output '### ARGON8474 base-8474 lineage'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474' branch -r --contains fdae2fd 2>&1 | Select-Object -First 10
Write-Output '### feat-home-consensus lineage'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474' branch -r --contains fdae2fd 2>&1 | Select-Object -First 10
Write-Output '### CLAUDE ARGON lineage of 8510 session'
git -C 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON' branch -r --contains (git -C 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON' rev-parse HEAD) 2>&1 | Select-Object -First 10
Write-Output '### ARGON6420 worktree list'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_6420' worktree list
Write-Output '### gauntlet/CROUTON/CLAUDE ARGON/ARGON6420 worktree lists (branch ownership)'
foreach ($r in @('C:/Users/D/Documents/collider_flutter_ARGON_8474_CROUTON_ALPHA','C:/Users/D/Documents/collider_flutter_CLAUDE ARGON','C:/Users/D/Documents/collider_flutter_ARGON_6420','C:/Users/D/Documents/collider_flutter__CLAUDE_live-models-consensus_20260927','C:/Users/D/Documents/collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023')) {
  Write-Output ('  --- ' + $r)
  git -C $r worktree list
}
