$ErrorActionPreference='SilentlyContinue'
$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-git-classify.json' -Raw | ConvertFrom-Json
$all = @()
foreach($r in $repos){
  $p=$r.path
  Write-Output ('### ' + $p + '  [def=' + $r.defaultBranch + ']')
  $wt = & git -C $p worktree list --porcelain 2>$null
  $cur=$null
  foreach($line in $wt){
    if($line -like 'worktree *'){ $cur=$line.Substring(9) }
    elseif($line -like 'branch *'){ $cur=$line.Substring(7) }
    elseif($line -eq 'detached'){ $cur='(detached)' }
  }
  foreach($line in (& git -C $p worktree list 2>$null)){
    $parts=$line -split '\s+',3
    $path=$parts[0]; $sha=$parts[1]; $br=$parts[2]
    $st=@(& git -C $path status --porcelain 2>$null)
    $dirty=if($st){($st | ForEach-Object { $_.Substring(0,2) } | Group-Object | ForEach-Object { $_.Name + '=' + $_.Count }) -join ','}else{'clean'}
    Write-Output ('   WT ' + $br + ' | ' + $dirty + ' | ' + $path)
  }
  foreach($s in (& git -C $p stash list --format='%gd|%ci|%s' 2>$null)){ if($s){ Write-Output ('   STASH ' + $s) } }
}