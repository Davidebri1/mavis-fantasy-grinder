
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
& git -C $m commit --amend --no-edit --no-verify -m "closeout 2026-12-10: preserve outstanding work on main [51 files; docs(35), assets(11), lib(4), .gitignore(1)]" 2>&1 | Select-Object -Last 1
& git -C $m log --oneline -1
& git -C $m show --name-only --pretty=format:'' HEAD | Measure-Object | Select-Object -ExpandProperty Count

Write-Output "=== gitlink audit across all committed work ==="
$all = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$seen=@{}
foreach($o in $all){
  foreach($c in @($o.commits)){
    $wt=$c.worktree
    if($seen.ContainsKey($wt)){ continue }
    $seen[$wt]=$true
    $gl = @(& git -C $wt ls-files -s 2>$null | Where-Object { $_ -match '^160000' })
    if($gl.Count -gt 0){
      Write-Output ("  " + $c.branch + " in " + $wt)
      $gl | ForEach-Object { Write-Output ("      " + $_) }
    }
  }
}
