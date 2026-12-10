
$ErrorActionPreference='Continue'
Write-Output "=== git processes (what are they?) ==="
Get-CimInstance Win32_Process -Filter "Name='git.exe'" -ErrorAction SilentlyContinue | Select-Object -First 6 ProcessId,@{n='cmd';e={$_.CommandLine}} | Format-Table -AutoSize | Out-String -Width 160

Write-Output "=== repos with an in-progress merge (MERGE_HEAD) ==="
$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json
foreach($r in $repos){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  if($common -ne $gd){ continue }
  foreach($wt in @(& git -C $p worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) })){
    if(-not (Test-Path $wt)){ continue }
    $mg = Join-Path ((& git -C $wt rev-parse --git-dir 2>$null)) 'MERGE_HEAD'
    if(Test-Path $mg){ Write-Output ("  MERGE IN PROGRESS: " + $wt + " (branch " + (& git -C $wt rev-parse --abbrev-ref HEAD) + ")") }
    $conf = @(& git -C $wt diff --name-only --diff-filter=U 2>$null)
    if($conf.Count -gt 0){ Write-Output ("  CONFLICTED: " + $wt + " -> " + ($conf -join ', ')) }
  }
}
