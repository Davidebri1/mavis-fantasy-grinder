$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\mavis-outlier'
$nl=[string][char]10
RG $m @('fetch','origin','--prune') | Out-Null
$main = (RG $m @('rev-parse','main')).Trim()
$feat = (RG $m @('rev-parse','feature/flow-collider-themes-batch1')).Trim()
$remoteMain = (RG $m @('rev-parse','origin/main')).Trim()
Write-Output ('main=' + $main.Substring(0,8) + ' origin/main=' + $remoteMain.Substring(0,8) + ' feat=' + $feat.Substring(0,8))
if ($main -ne $remoteMain) {
  git -C $m merge-base --is-ancestor $main $remoteMain
  if ($LASTEXITCODE -eq 0) { RG $m @('update-ref','refs/heads/main',$remoteMain,$main) | Out-Null; $main = $remoteMain; Write-Output 'main fast-forwarded to origin/main' }
  else { Write-Output 'main diverged - leaving it alone' }
}
$tree = ([string](RG $m @('merge-tree','--write-tree',$main,$feat))).Trim()
Write-Output ('merge tree: ' + $tree)
$msg = 'Merge branch ''feature/flow-collider-themes-batch1'' into main' + $nl + $nl +
'closeout 2026-12-10: brings the final git closeout table (259 branch rows over 37 repositories),' + $nl +
'the closeout report and the published HTML view into main. The merge is clean - git merge-tree' + $nl +
'reported no conflicts.'
Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_msg_momerge2.txt' -Value $msg -Encoding UTF8
$c = (RG $m @('commit-tree',$tree,'-p',$main,'-p',$feat,'-F','C:\Users\D\mavis-outlier\tools\_msg_momerge2.txt')).Trim()
Write-Output ('merge commit: ' + $c)
RG $m @('update-ref','refs/heads/main',$c,$main) | Out-Null
Write-Output ('push main: ' + (RG $m @('push','origin','main')))
RG $m @('fetch','origin') | Out-Null
Write-Output ('remote main: ' + (RG $m @('rev-parse','origin/main')) + ' local main: ' + (RG $m @('rev-parse','main')))
