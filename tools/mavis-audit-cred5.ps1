
$ErrorActionPreference='Continue'
Write-Output "=== A. is 65871ed (ARGON_8474 credential files) mine or pre-existing? ==="
$a='C:\Users\D\Documents\collider_flutter_ARGON_8474'
& git -C $a log -1 --pretty=format:'%h %an %ae %ad %s' 65871ed 2>&1
Write-Output ""
Write-Output "-- is it published (in origin/main)? --"
& git -C $a branch -r --contains 65871ed 2>&1
Write-Output "-- all branches containing it --"
& git -C $a branch -a --contains 65871ed 2>&1
Write-Output "-- my sweep commits in ARGON_8474 (none should touch credential files) --"
& git -C $a show --name-only --pretty=format:'' acb7606 2>$null | Where-Object { $_ -match 'collider_config|configurator' }
Write-Output "(empty above = my commits did not touch credential files)"
Write-Output ""
Write-Output "=== B. FAST credential audit: git grep each sweep commit tree ==="
$all = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$seen=@{}
$realHits=@()
foreach($o in $all){
  foreach($c in @($o.commits)){
    $wt=$c.worktree; $k="$wt|$($c.sha)"
    if($seen.ContainsKey($k)){ continue }
    $seen[$k]=$true
    $g = @(& git -C $wt grep -l -I -E 'sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}' $c.sha 2>$null)
    if($g.Count -gt 0){
      foreach($f in $g){ $realHits += [pscustomobject]@{ wt=$wt; branch=$c.branch; sha=$c.sha; file=($f -replace '^[^:]+:','') } }
    }
  }
}
foreach($h in $realHits){ Write-Output ("  HIT " + $h.branch + " :: " + $h.file + "  sha=" + $h.sha) }
Write-Output ("TOTAL real credential hits in sweep commits: " + $realHits.Count)
