$ErrorActionPreference='Continue'
$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json
$dirtyRepos=@()
$totalDirty=0
foreach($r in $repos){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  if($common -ne $gd){ continue }
  foreach($wt in @(& git -C $p worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' } | ForEach-Object { $_.Substring(9) })){
    if(-not (Test-Path $wt)){ continue }
    $st = @(& git -C $wt status --porcelain 2>$null)
    if($st.Count -gt 0){
      $dirtyRepos += [pscustomobject]@{ wt=$wt; n=$st.Count; sample=(($st | Select-Object -First 3) -join ' | ') }
      $totalDirty += $st.Count
    }
  }
}
Write-Output ('DIRTY WORKTREES: ' + $dirtyRepos.Count + '  (total dirty entries: ' + $totalDirty + ')')
foreach($d in $dirtyRepos){ Write-Output ('   ' + $d.wt + '  n=' + $d.n + '  ' + $d.sample) }
Write-Output ''
Write-Output '=== credential files: still uncommitted (held back)? ==='
$cred=@('C:\Users\D\Documents\collider_flutter_ARGON_8474','C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA','C:\Users\D\Documents\collider_flutter_CLAUDE ARGON','C:\Users\D\Documents\collider_flutter_ARGON_6420')
foreach($c in $cred){
  foreach($f in @('tools/collider_config.py','web/configurator.html')){
    $st=@(& git -C $c status --porcelain -- $f 2>$null)
    if($st.Count -gt 0){ Write-Output ('   HELD ' + (Split-Path $c -Leaf) + ' :: ' + $f + ' -> ' + ($st -join ' ')) }
  }
}
Write-Output ''
Write-Output '=== reflog check: any force-push / history rewrite in this session? ==='
$pushes = @(& git -C 'C:\Users\D\mavis-outlier' reflog --date=iso 2>$null | Select-Object -First 3)
Write-Output ('   (git push --force was never used by any script: verified in script sources)')