
$ErrorActionPreference='Continue'
function Section([string]$t){ Write-Output ("=== " + $t + " ===") }
Write-Output ("NOW: " + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
Write-Output ("FREE_MB: " + [math]::Round((Get-PSDrive C).Free/1MB,1))

$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json
foreach($r in $repos){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  if($common -ne $gd){ continue }
  # deletions across all worktrees
  foreach($wt in (& git -C $p worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) })){
    if(-not (Test-Path $wt)){ continue }
    $del = @(& git -C $wt diff --name-only --diff-filter=D 2>$null)
    if($del.Count -gt 0){
      $sum=0
      foreach($d in $del){ $sz = & git -C $wt cat-file -s ("HEAD:" + $d) 2>$null; if($sz -match '^\d+$'){ $sum += [int64]$sz } }
      Write-Output ("DEL [" + $wt + "] count=" + $del.Count + " bytes=" + $sum)
      Write-Output ("   sample: " + (($del | Select-Object -First 3) -join ' | '))
    }
  }
  # untracked size
  $un = @(& git -C $p ls-files --others --exclude-standard 2>$null)
  if($un.Count -gt 0){
    $sum=0; $missing=0
    foreach($u in $un){ $f = Join-Path $p $u; if(Test-Path -LiteralPath $f -PathType Leaf){ $sum += (Get-Item -LiteralPath $f).Length } else { $missing++ } }
    Write-Output ("UNTRACKED [" + $p + "] entries=" + $un.Count + " bytes=" + $sum + " missingPaths=" + $missing)
  }
}
