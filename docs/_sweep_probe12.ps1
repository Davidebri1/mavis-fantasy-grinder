$ErrorActionPreference='SilentlyContinue'
Write-Output '### git identity'
git config --global --get user.name
git config --global --get user.email
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474' config --get user.email
git -C 'C:/Users/D/Documents/gtoons' config --get user.email
Write-Output '### HEAD configurator.html secrets (are keys pre-existing?)'
$h = git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474' show 'HEAD:web/configurator.html'
$w = Get-Content -LiteralPath 'C:/Users/D/Documents/collider_flutter_ARGON_8474/web/configurator.html' -Raw
$pat = 'sk-[A-Za-z0-9_\-]{10,}'
$hk = ([regex]::Matches(($h -join [char]10), $pat) | ForEach-Object { $_.Value } | Sort-Object -Unique)
$wk = ([regex]::Matches($w, $pat) | ForEach-Object { $_.Value } | Sort-Object -Unique)
Write-Output ('  HEAD keys=' + $hk.Count + '  WORKTREE keys=' + $wk.Count)
$newk = $wk | Where-Object { $hk -notcontains $_ }
Write-Output ('  NEW-in-worktree keys: ' + $(if ($newk) { $newk -join ',' } else { '(none)' }))
Write-Output '### zero-commit repos status'
foreach ($d in @('C:/Users/D/Documents/collider_unified_7423','C:/Users/D/Documents/gauntlet','C:/Users/D/Documents/collider_flutter_GEMINI_8922')) {
  Write-Output ('  --- ' + $d)
  git -C $d status --short | Select-Object -First 20 | ForEach-Object { Write-Output ('    ' + $_) }
  Write-Output ('    commits=' + (git -C $d rev-list --count --all 2>&1))
  Write-Output ('    branch=' + (git -C $d rev-parse --abbrev-ref HEAD 2>&1))
}
Write-Output '### CROUTON_ALPHA staged state'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474_CROUTON_ALPHA' diff --cached --name-status
Write-Output '### Mimo main staged state'
git -C 'C:/Users/D/Documents/collider-source-Mimo' diff --cached --name-status
Write-Output '### ARGON8474 main-tree staged state'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474' diff --cached --name-status
Write-Output '### flash41923 staged state'
git -C 'C:/Users/D/Documents/collider_source_builds/flash41923' diff --cached --name-status