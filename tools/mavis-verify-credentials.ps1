
$ErrorActionPreference='Continue'
Write-Output "=== credential files: still dirty (not committed)? ==="
$cred = @(
 @('C:\Users\D\Documents\collider_flutter_ARGON_8474','tools/collider_config.py'),
 @('C:\Users\D\Documents\collider_flutter_ARGON_8474','web/configurator.html'),
 @('C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA','tools/collider_config.py'),
 @('C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA','web/configurator.html'),
 @('C:\Users\D\Documents\collider_flutter_CLAUDE ARGON','tools/collider_config.py'),
 @('C:\Users\D\Documents\collider_flutter_CLAUDE ARGON','web/configurator.html'),
 @('C:\Users\D\Documents\collider_flutter_ARGON_6420','tools/collider_config.py'),
 @('C:\Users\D\Documents\collider_flutter_ARGON_6420','web/configurator.html')
)
foreach($c in $cred){
  $repo=$c[0]; $f=$c[1]
  if(-not (Test-Path $repo)){ continue }
  $st = @(& git -C $repo status --porcelain -- $f 2>$null)
  $tracked = @(& git -C $repo ls-files -- $f 2>$null)
  Write-Output ("  " + $repo.Replace('C:\Users\D\Documents\','') + " :: " + $f)
  Write-Output ("      status=[" + ($st -join ' ') + "]  tracked=" + ($tracked.Count -gt 0))
}
Write-Output ""
Write-Output "=== do the credential files appear in ANY commit made by this sweep? ==="
$hits = 0
foreach($c in $cred){
  $repo=$c[0]; $f=$c[1]
  if(-not (Test-Path $repo)){ continue }
  $log = @(& git -C $repo log --all --oneline --since='2026-12-10 00:00' -- $f 2>$null)
  if($log.Count -gt 0){ $hits++; Write-Output ("  LEAK RISK " + $repo + " " + $f + " -> " + ($log -join ' | ')) }
}
Write-Output ("  commits touching credential files since 2026-12-10: " + $hits)

Write-Output ""
Write-Output "=== sweep commits: does any added-file blob contain an sk- key? ==="
$all = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$seen=@{}
$leaks=0
foreach($o in $all){
  foreach($c in @($o.commits)){
    $wt=$c.worktree
    $key=$wt+'|'+$c.sha
    if($seen.ContainsKey($key)){ continue }
    $seen[$key]=$true
    $files = @(& git -C $wt show --name-only --pretty=format:'' $c.sha 2>$null | Where-Object { $_ })
    foreach($f in $files){
      if($f -match 'collider_config\.py$|configurator\.html$|vision-config\.ps1$'){ $leaks++; Write-Output ("  HOLD-LEAK " + $f + " in " + $c.branch) }
    }
  }
}
Write-Output ("  credential files committed: " + $leaks)
