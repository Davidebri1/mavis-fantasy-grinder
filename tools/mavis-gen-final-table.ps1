$ErrorActionPreference='Continue'
$OUT='C:\Users\D\mavis-outlier\docs\mavis-git-closeout-2026-12-10.md'
$commits = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$merge=@{}; $fp=@{}
if(Test-Path 'C:\Users\D\mavis-outlier\tools\mavis-merge-results.jsonl'){ Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-merge-results.jsonl' | ForEach-Object { $o=$_|ConvertFrom-Json; $merge[$o.repo]=$o } }
if(Test-Path 'C:\Users\D\mavis-outlier\tools\mavis-final-push.jsonl'){ Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-final-push.jsonl' | ForEach-Object { $o=$_|ConvertFrom-Json; $fp[$o.repo]=$o } }
$rows=New-Object System.Collections.ArrayList
foreach($c in $commits){
  $repo=$c.repo; $name=Split-Path $repo -Leaf
  $cList=@($c.commits); $rList=@($c.restored); $dList=@($c.deletedRecorded); $hList=@($c.held)
  $mrec=$merge[$repo]; $frec=$fp[$repo]
  $pushed=@(); $skipped=@(); $merged=@(); $notMerged=@()
  if($frec){
    $pushed += @($frec.pushes | ForEach-Object { $_.branch })
    $skipped += @($frec.skipped | ForEach-Object { $_.branch + ' (' + $_.why + ')' })
  }
  if($mrec){
    $merged += @($mrec.merges | Where-Object { $_.result -eq 'merged' } | ForEach-Object { $_.branch })
    $notMerged += @($mrec.merges | Where-Object { $_.result -ne 'merged' } | ForEach-Object { $_.branch })
  }
  $branches = @($cList | ForEach-Object { $_.branch })
  $fileCount = ($cList | Measure-Object files -Sum).Sum
  if($null -eq $fileCount){ $fileCount=0 }
  $what=@()
  if($cList.Count -gt 0){ $what += ($fileCount.ToString() + ' files in ' + $cList.Count + ' commit(s)') }
  if($rList.Count -gt 0){ $what += ('restored ' + (($rList | Measure-Object count -Sum).Sum) + ' deleted files') }
  if($dList.Count -gt 0){ $what += ('recorded ' + (($dList | Measure-Object count -Sum).Sum) + ' deletions') }
  if($what.Count -eq 0){ $what += 'no uncommitted work in window' }
  $held = ($hList | ForEach-Object { $_.file } | Sort-Object -Unique) -join ', '
  $left=@()
  if($held){ $left += 'HELD BACK (credentials): ' + $held }
  if($notMerged.Count -gt 0){ $left += 'not merged (conflict): ' + ($notMerged -join ', ') }
  if($skipped.Count -gt 0){ $left += 'push skipped: ' + ($skipped -join '; ') }
  if($left.Count -eq 0){ $left += 'nothing outstanding' }
  [void]$rows.Add([pscustomobject]@{
    repo=$name; path=$repo
    what=($what -join '; ')
    branches=(($branches | Sort-Object -Unique) -join ', ')
    pushed=($pushed.Count); pushedNames=(($pushed | Sort-Object -Unique) -join ', ')
    merged=($merged.Count); mergedNames=(($merged | Sort-Object -Unique) -join ', ')
    notMerged=($notMerged.Count)
    left=($left -join ' | ')
  })
}
$rows | Export-Csv -Path 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-table.csv' -NoTypeInformation -Encoding UTF8
Write-Output ('ROWS: ' + $rows.Count)
Write-Output ('total commits: ' + (($rows | ForEach-Object { $_.what }) | Out-String).Length)
Write-Output ('total pushed branches: ' + (($rows | Measure-Object pushed -Sum).Sum))
Write-Output ('total merged branches: ' + (($rows | Measure-Object merged -Sum).Sum))
Write-Output ('repos with something left: ' + @($rows | Where-Object { $_.left -ne 'nothing outstanding' }).Count)