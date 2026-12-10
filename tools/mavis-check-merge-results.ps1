
$ErrorActionPreference='Continue'
$all = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-merge-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
Write-Output "=== repos with merges performed ==="
foreach($o in $all){
  $m = @($o.merges)
  if($m.Count -gt 0){
    Write-Output ("REPO " + $o.tag)
    $m | ForEach-Object { Write-Output ("   " + $_.branch + " -> " + $_.result + " " + $_.commit + " conflict=[" + $_.conflict + "]") }
    Write-Output ("   notes: " + (@($o.notes) -join ' | '))
  }
}
Write-Output ""
Write-Output "=== repos where default branch has a worktree but 0 merges (already-in-default) ==="
foreach($o in $all){
  if(@($o.merges).Count -eq 0){ Write-Output ("   " + $o.tag + " :: " + (@($o.notes) -join ' | ')) }
}
