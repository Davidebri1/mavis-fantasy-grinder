
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== worktree list --porcelain (raw) ==="
& git -C $m worktree list --porcelain
Write-Output ""
Write-Output "=== parsed by the script's logic ==="
$wts = @(& git -C $m worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) })
Write-Output ("count=" + $wts.Count)
foreach($wt in $wts){
  $exists = Test-Path $wt
  $br = if($exists){ (& git -C $wt rev-parse --abbrev-ref HEAD 2>$null) } else { 'N/A' }
  Write-Output ("   wt=[" + $wt + "] exists=" + $exists + " branch=[" + $br + "]")
}
Write-Output ""
Write-Output "=== default branch detection ==="
$remotes=@(& git -C $m remote)
Write-Output ("remotes: " + ($remotes -join ','))
$sym=(& git -C $m ls-remote --symref origin HEAD 2>$null | Select-String 'ref:' | ForEach-Object { ($_ -split 'refs/heads/')[1] } | Select-Object -First 1)
Write-Output ("symref default=[" + $sym + "]")
