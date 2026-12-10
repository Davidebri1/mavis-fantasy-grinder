$ErrorActionPreference='SilentlyContinue'
function Info($p, $cur) {
  $mainTip = (git -C $p rev-parse main 2>$null)
  $om = (git -C $p rev-parse origin/main 2>$null)
  Write-Output ("REPO=" + $p + " cur=" + $cur)
  Write-Output ("   localMain=" + $mainTip + " originMain=" + $om)
  if ($om -and $mainTip) {
    git -C $p merge-base --is-ancestor $mainTip $om
    if ($LASTEXITCODE -eq 0) { Write-Output '   origin/main is AHEAD of local main -> main moved' }
    else { Write-Output '   local main is NOT behind origin/main (or unrelated)' }
  }
  Write-Output ("   origin/main subjects: " + ((git -C $p log --oneline -3 origin/main 2>$null) -join ' | '))
}
Info 'C:/Users/D/Documents/collider_flutter_ARGON_8474' 'closeout/base-8474'
Info 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/feat-home-consensus-voting' 'feat/home-consensus-voting-20261210'
Info 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/feat-auto-20261207-ced20dda' 'feat/auto-20261207-ced20dda'
Info 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/feat-device-tester' 'feat/device-tester'
Info 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/feat-test-launcher' 'feat/test-launcher'
Info 'C:/Users/D/Documents/collider_flutter_ARGON_8474/.worktrees/wp4-wp5' 'closeout/wp4-wp5'
Info 'C:/Users/D/Documents/collider_source_builds/flash41923' 'session-41924-argon-high'
Info 'C:/Users/D/Documents/collider_source_builds/argon-port-argon' 'port/argon-37418'
Info 'C:/Users/D/Documents/mavis-collider-pane' 'rename/pane'
Info 'C:/Users/D/Documents/glm533flash-collider-files' 'feature/glm533flash-closeout'
Info 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON' 'session-8510-prd5-compliance'
Info 'C:/Users/D/Documents/collider_flutter_CLAUDE_20261020' 'session-41930-hydrogen'
Info 'C:/Users/D/Documents/collider_flutter_ARGON_8474_CROUTON_ALPHA' 'crouton-alpha'
Info 'C:/Users/D/Documents/collider_crouton_alpha' 'crouton-alpha'
Info 'C:/Users/D/Documents/collider_flutter_ARGON_6420' 'hydrogen-6426'
Write-Output '### collider-source-Mimo main: is the local commit already upstream?'
git -C 'C:/Users/D/Documents/collider-source-Mimo' log --oneline main..origin/main | Select-Object -First 5
Write-Output ('  local-only: ' + ((git -C 'C:/Users/D/Documents/collider-source-Mimo' log --oneline origin/main..main) -join ' | '))
Write-Output ('  cherry: ' + ((git -C 'C:/Users/D/Documents/collider-source-Mimo' cherry origin/main main) -join ' | '))
Write-Output '### gl533 main local-only'
git -C 'C:/Users/D/Documents/glm533flash-collider' log --oneline origin/main..main
Write-Output '### v8.4 local-only'
git -C 'C:/Users/D/Documents/collider_flutter_raycast/Collider_source_v8.4' log --oneline origin/main..main
Write-Output '### upstream remote branches for gh_main_9d86 family (all remotes)'
git -C 'C:/Users/D/Documents/collider-source-Mimo' branch -r | Select-String -Pattern '9d86|keyless|v920|bundle'
Write-Output '### CLAUDE ARGON dev/editor contents check'
Get-ChildItem -LiteralPath 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON/dev/editor' -Force | Select-Object -First 15 | ForEach-Object { Write-Output ('  ' + $_.Name) }
Write-Output '### CLAUDE ARGON dev untracked file count by ext'
git -C 'C:/Users/D/Documents/collider_flutter_CLAUDE ARGON' ls-files --others --exclude-standard | ForEach-Object { [System.IO.Path]::GetExtension($_) } | Group-Object | Sort-Object Count -Descending | Select-Object -First 12 | ForEach-Object { Write-Output ('  ' + $_.Name + ' ' + $_.Count) }
Write-Output '### drives'
Get-PSDrive -PSProvider FileSystem | ForEach-Object { Write-Output ('  ' + $_.Name + ' free=' + [math]::Round($_.Free/1GB,1) + 'GB') }
