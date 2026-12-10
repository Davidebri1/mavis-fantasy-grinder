$ErrorActionPreference='SilentlyContinue'
foreach($p in @('C:\Users\D\Documents\collider_unified_7423','C:\Users\D\Documents\Codex\2026-12-07\how-can-you-help-me-what\work\Collider-8437','C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3','C:\Users\D\Documents\The_Seer','C:\Users\D\Documents\collider_source_v9_2_0','C:\Users\D\Documents\.mavis-review\source-main')){
  if(-not(Test-Path $p)){continue}
  Write-Output ('### ' + $p)
  Write-Output ('  common=' + (& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null))
  Write-Output ('  gitdir=' + (& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null))
  Write-Output ('  head=' + (& git -C $p rev-parse --abbrev-ref HEAD 2>$null) + ' sha=' + (& git -C $p rev-parse --short HEAD 2>$null))
  Write-Output ('  remotes=' + ((& git -C $p remote -v 2>$null) -join ' ; '))
  Write-Output ('  status=' + ((& git -C $p status --porcelain 2>$null) -join ' | '))
  Write-Output ('  branches=' + ((& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)|%(upstream:short)' refs/heads 2>$null) -join ' ; '))
}
'=== collider-source-Mimo ahead/behind origin/main ==='
git -C 'C:\Users\D\Documents\collider-source-Mimo' rev-list --left-right --count origin/main...main
'=== is Mimo 9b05972 pushed anywhere? ==='
git -C 'C:\Users\D\Documents\collider-source-Mimo' branch -r --contains 9b05972 2>&1
'=== live remote main file: does it have the phone market? ==='
git -C 'C:\Users\D\Documents\collider-source-Mimo' ls-tree -r --name-only origin/main -- lib/features/theme/ | Out-String