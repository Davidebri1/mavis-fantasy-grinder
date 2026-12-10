$ErrorActionPreference='Continue'
$commits = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$pass2  = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-final-commit.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$pm = @{}; $fp = @{}; $mg = @{}
Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-pushmerge-results.jsonl' | ForEach-Object { $o=$_|ConvertFrom-Json; $pm[$o.repo]=$o }
Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-final-push.jsonl' | ForEach-Object { $o=$_|ConvertFrom-Json; $fp[$o.repo]=$o }
Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-merge-results.jsonl' | ForEach-Object { $o=$_|ConvertFrom-Json; $mg[$o.repo]=$o }
$rows=New-Object System.Collections.ArrayList
foreach($c in $commits){
  $repo=$c.repo; $name=Split-Path $repo -Leaf
  $c1=@($c.commits); $r1=@($c.restored); $d1=@($c.deletedRecorded); $h1=@($c.held)
  $p2 = $pass2 | Where-Object { $_.repo -eq $repo }
  $c2=@(); $h2=@()
  if($p2){ $c2=@($p2.commits); $h2=@($p2.held) }
  $allC = $c1 + $c2
  $pushed=@(); $blocked=@()
  if($pm.ContainsKey($repo)){
    $pushed += @($pm[$repo].pushes | Where-Object { $_.ok } | ForEach-Object { $_.branch })
    $blocked += @($pm[$repo].pushes | Where-Object { -not $_.ok } | ForEach-Object { $_.branch })
  }
  if($fp.ContainsKey($repo)){
    $pushed += @($fp[$repo].pushed | ForEach-Object { $_.branch })
    $blocked += @($fp[$repo].skipped | Where-Object { $_.why -like 'diverged*' -or $_.why -like '*rejected*' -or $_.why -like '*error*' } | ForEach-Object { $_.branch })
  }
  $merged=@(); $notMerged=@(); $defNote=''
  if($mg.ContainsKey($repo)){
    $merged += @($mg[$repo].merges | Where-Object { $_.result -eq 'merged' } | ForEach-Object { $_.branch })
    $notMerged += @($mg[$repo].merges | Where-Object { $_.result -ne 'merged' } | ForEach-Object { $_.branch })
    $defNote = (@($mg[$repo].notes | Where-Object { $_ -like 'default push:*' -or $_ -like '*DIVERGED*' }) -join '')
  }
  $files=0; foreach($x in $allC){ $files += $x.files }
  $restored=0; foreach($x in $r1){ $restored += $x.count }
  $deletedRec=0; foreach($x in $d1){ $deletedRec += $x.count }
  $heldFiles = @(@($h1 | ForEach-Object { $_.file }) + @($h2 | ForEach-Object { $_.file }) | Sort-Object -Unique)
  $what=@()
  if($allC.Count -gt 0){ $what += ($files.ToString() + ' files in ' + $allC.Count + ' commit(s)') }
  if($restored -gt 0){ $what += ('restored ' + $restored + ' accidentally-deleted files') }
  if($deletedRec -gt 0){ $what += ('recorded ' + $deletedRec + ' deliberate deletions') }
  if($what.Count -eq 0){ $what += 'no uncommitted work in window' }
  $left=@()
  if($heldFiles.Count -gt 0){ $left += ('HELD BACK (credentials): ' + ($heldFiles -join ', ')) }
  if($notMerged.Count -gt 0){ $left += ('conflict - left pushed, not merged: ' + $notMerged.Count + ' branch(es)') }
  if($blocked.Count -gt 0){ $left += ('push blocked, not force-pushed: ' + (($blocked | Sort-Object -Unique) -join ', ')) }
  if($defNote -like '*DIVERGED*'){ $left += 'default branch diverged from remote - not force-pushed' }
  if($left.Count -eq 0){ $left += 'nothing outstanding' }
  [void]$rows.Add([pscustomobject]@{
    repo=$name; path=$repo
    what=($what -join '; ')
    branches=((@($allC | ForEach-Object { $_.branch })) | Sort-Object -Unique) -join ', '
    pushed=(@($pushed | Sort-Object -Unique)).Count
    merged=(@($merged | Sort-Object -Unique)).Count
    notMerged=(@($notMerged | Sort-Object -Unique)).Count
    left=($left -join ' | ')
  })
}
$rows | Export-Csv -Path 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-table.csv' -NoTypeInformation -Encoding UTF8
Write-Output ('ROWS=' + $rows.Count)
Write-Output ('TOTAL_PUSHED_BRANCHES=' + (($rows | Measure-Object pushed -Sum).Sum))
Write-Output ('TOTAL_MERGED_BRANCHES=' + (($rows | Measure-Object merged -Sum).Sum))
Write-Output ('TOTAL_CONFLICT_BRANCHES=' + (($rows | Measure-Object notMerged -Sum).Sum))
Write-Output ('REPOS_CLEAN=' + @($rows | Where-Object { $_.left -eq 'nothing outstanding' }).Count)