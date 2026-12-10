$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\mavis-outlier'
$nl=[string][char]10
$main = (RG $m @('rev-parse','main')).Trim()
$feat = (RG $m @('rev-parse','feature/flow-collider-themes-batch1')).Trim()
$tree = RG $m @('merge-tree','--write-tree',$main,$feat)
$tree = ([string]$tree).Trim()
Write-Output ("merge tree: " + $tree)
$msg = 'Merge branch ''feature/flow-collider-themes-batch1'' into main' + $nl + $nl +
'closeout 2026-12-10: brings the repo audit tooling, the refreshed memex compliance report and' + $nl +
'the closeout scripts into main. Merge is clean (git merge-tree reported no conflicts).'
Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_msg_momerge.txt' -Value $msg -Encoding UTF8
$c = (RG $m @('commit-tree',$tree,'-p',$main,'-p',$feat,'-F','C:\Users\D\mavis-outlier\tools\_msg_momerge.txt')).Trim()
Write-Output ("merge commit: " + $c)
RG $m @('update-ref','refs/heads/main',$c,$main) | Out-Null
Write-Output ('push main: ' + (RG $m @('push','origin','main')))
RG $m @('fetch','origin') | Out-Null
Write-Output ('remote main: ' + (RG $m @('rev-parse','origin/main')))
Write-Output ('local main : ' + (RG $m @('rev-parse','main')))
