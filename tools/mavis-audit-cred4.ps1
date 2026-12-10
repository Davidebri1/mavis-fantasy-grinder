
$ErrorActionPreference='Continue'
$s='C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3'
Write-Output "=== was the closeout branch pushed anywhere? ==="
& git -C $s branch -a -v 2>&1 | Select-Object -First 10
Write-Output "-- contains a58ce41 --"
& git -C $s branch -a --contains a58ce41 2>&1
Write-Output "-- does the file exist in the parent commit? --"
& git -C $s cat-file -e 'a58ce41^:tools/collider_config.py' 2>&1
Write-Output ("parent has file: exit=" + $LASTEXITCODE)
Write-Output ""
Write-Output "=== push/merge record for this repo ==="
Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-pushmerge-results.jsonl' | ForEach-Object { $o=$_|ConvertFrom-Json; if($o.repo -like '*push_8474_clean_v3*'){ Write-Output (($_ | ConvertFrom-Json).pushes | ConvertTo-Json -Depth 4); Write-Output (($o.merges | ConvertTo-Json -Depth 4)) } }
Write-Output ""
Write-Output "=== comprehensive credential scan across ALL sweep commits ==="
$all = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$seen=@{}
$hits=@()
foreach($o in $all){
  foreach($c in @($o.commits)){
    $wt=$c.worktree
    $key="$wt|$($c.sha)"
    if($seen.ContainsKey($key)){ continue }
    $seen[$key]=$true
    $files = @(& git -C $wt show --name-only --pretty=format:'' $c.sha 2>$null | Where-Object { $_ })
    foreach($f in $files){
      $blob = & git -C $wt show "$($c.sha):$($f)" 2>$null
      if(-not $blob){ continue }
      $m = @($blob | Select-String -Pattern 'sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}' -AllMatches)
      if($m.Count -gt 0){
        $hits += [pscustomobject]@{ wt=$wt; branch=$c.branch; sha=$c.sha; file=$f; matches=$m.Count }
      }
    }
  }
}
foreach($h in $hits){ Write-Output ("  HIT " + $h.branch + " :: " + $h.file + " (" + $h.matches + " lines)") }
Write-Output ("TOTAL credential-bearing files in sweep commits: " + $hits.Count)
