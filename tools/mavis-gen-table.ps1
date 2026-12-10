
$ErrorActionPreference='Continue'
$OUT='C:\Users\D\mavis-outlier\docs\mavis-git-closeout-2026-12-10.md'
$commits = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$pm = @{}
if(Test-Path 'C:\Users\D\mavis-outlier\tools\mavis-pushmerge-results.jsonl'){
  Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-pushmerge-results.jsonl' | ForEach-Object { $o=$_|ConvertFrom-Json; $pm[$o.repo]=$o }
}
$rows = New-Object System.Collections.ArrayList
foreach($c in $commits){
  $repo = $c.repo
  $name = Split-Path $repo -Leaf
  $cList = @($c.commits)
  $rList = @($c.restored)
  $dList = @($c.deletedRecorded)
  $hList = @($c.held)
  $mrec = $pm[$repo]
  $pushed=0; $pushFail=0; $merged=0; $conf=0
  $pushNames=@(); $mergeNames=@(); $confNames=@()
  if($mrec){
    foreach($p in @($mrec.pushes)){ if($p.ok){$pushed++}else{$pushFail++; $pushNames += $p.branch + ' (FAILED: ' + $p.detail + ')'} }
    foreach($m in @($mrec.merges)){ if($m.result -eq 'merged'){$merged++; $mergeNames += $m.branch} elseif($m.result -like 'conflict*'){$conf++; $confNames += $m.branch + ' <- ' + $m.conflict} }
  }
  # branches with commits
  $branches = ($cList | ForEach-Object { $_.branch + ' (' + $_.sha + ', ' + $_.files + 'f)' }) -join '; '
  $what = @()
  if($cList.Count -gt 0){ $what += ($cList | Measure-Object files -Sum).Sum.ToString() + ' files in ' + $cList.Count + ' commit(s)' }
  if($rList.Count -gt 0){ $what += ('RESTORED ' + (($rList | Measure-Object count -Sum).Sum) + ' deleted files') }
  if($dList.Count -gt 0){ $what += ('recorded ' + (($dList | Measure-Object count -Sum).Sum) + ' deletions') }
  $held = ($hList | ForEach-Object { $_.file } | Sort-Object -Unique) -join ', '
  $left = @()
  if($held){ $left += 'held back: ' + $held }
  if($conf){ $left += 'not merged (conflict): ' + ($confNames -join ' | ') }
  if($pushFail){ $left += 'push failed: ' + ($pushNames -join ' | ') }
  if($cList.Count -eq 0 -and $rList.Count -eq 0 -and $dList.Count -eq 0){ $left += 'nothing dirty in window' }
  [void]$rows.Add([pscustomobject]@{
    repo=$name; path=$repo
    what=($what -join '; ')
    branches=$branches
    pushed=$pushed; pushFail=$pushFail
    merged=$merged; conf=$conf
    mergeNames=($mergeNames -join '; ')
    left=($left -join ' | ')
  })
}
$rows | Export-Csv -Path 'C:\Users\D\mavis-outlier\tools\mavis-closeout-table.csv' -NoTypeInformation -Encoding UTF8
Write-Output ("ROWS: " + $rows.Count)
Write-Output ("TOTAL pushes OK: " + (($rows | Measure-Object pushed -Sum).Sum))
Write-Output ("TOTAL push failures: " + (($rows | Measure-Object pushFail -Sum).Sum))
Write-Output ("TOTAL merged: " + (($rows | Measure-Object merged -Sum).Sum))
Write-Output ("TOTAL conflicts: " + (($rows | Measure-Object conf -Sum).Sum))
