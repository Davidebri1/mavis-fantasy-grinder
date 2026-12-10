
$ErrorActionPreference='Continue'
Write-Output "=== DECISIVE: did a sweep commit CHANGE a credential-bearing blob vs its parent? ==="
$all = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$seen=@{}
$changed=@()
foreach($o in $all){
  foreach($c in @($o.commits)){
    $wt=$c.worktree; $k="$wt|$($c.sha)"
    if($seen.ContainsKey($k)){ continue }
    $seen[$k]=$true
    $g = @(& git -C $wt grep -l -I -E 'sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}' $c.sha 2>$null)
    if($g.Count -eq 0){ continue }
    foreach($f in $g){
      $path = ($f -replace '^[^:]+:','')
      $diff = @(& git -C $wt diff --name-only "$($c.sha)^" $c.sha -- $path 2>$null)
      if($diff.Count -gt 0){
        $changed += [pscustomobject]@{ wt=$wt; branch=$c.branch; sha=$c.sha; file=$path }
      }
    }
  }
}
foreach($ch in $changed){ Write-Output ("  CHANGED-BY-SWEEP " + $ch.branch + " :: " + $ch.file + "  sha=" + $ch.sha) }
Write-Output ("TOTAL sweep commits that INTRODUCED key material: " + $changed.Count)
Write-Output ""
Write-Output "=== sample false-positive check: web/proxy/libcurl/index.mjs + themes.json + media_gen.dart ==="
$m='C:\Users\D\Documents\collider-source-Mimo'
& git -C $m grep -n -I -E 'sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}' 9131cce -- web/proxy/libcurl/index.mjs 2>$null | Select-Object -First 2
Write-Output "-- media_gen.dart --"
& git -C $m grep -n -I -E 'sk-[A-Za-z0-9_-]{20,}' af1d8fb -- lib/core/api/media_gen.dart 2>$null | Select-Object -First 2
