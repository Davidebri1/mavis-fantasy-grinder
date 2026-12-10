$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\mavis-outlier'
$nl=[string][char]10
RG $m @('add','-A') | Out-Null
$msg = 'closeout 2026-12-10: final verification scripts for the published closeout report' + $nl + $nl +
'Restage and live-verify the deployed report page (HTTP status, content type, row count) and print the' + $nl +
'final cleanliness state of the repositories that were touched.'
Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_msg_verify.txt' -Value $msg -Encoding UTF8
Write-Output (RG $m @('commit','-F','C:\Users\D\mavis-outlier\tools\_msg_verify.txt'))
Write-Output ('status: [' + (RG $m @('status','--porcelain=v1')) + ']')
Write-Output ('push feature: ' + (RG $m @('push','origin','feature/flow-collider-themes-batch1')))
RG $m @('fetch','origin','--prune') | Out-Null
$main = (RG $m @('rev-parse','main')).Trim()
$feat = (RG $m @('rev-parse','feature/flow-collider-themes-batch1')).Trim()
$remoteMain = (RG $m @('rev-parse','origin/main')).Trim()
if ($main -ne $remoteMain) { git -C $m merge-base --is-ancestor $main $remoteMain; if ($LASTEXITCODE -eq 0) { RG $m @('update-ref','refs/heads/main',$remoteMain,$main) | Out-Null; $main = $remoteMain } }
$tree = ([string](RG $m @('merge-tree','--write-tree',$main,$feat))).Trim()
$msg2 = 'Merge branch ''feature/flow-collider-themes-batch1'' into main' + $nl + $nl + 'closeout 2026-12-10: final verification scripts.'
Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_msg_momerge5.txt' -Value $msg2 -Encoding UTF8
$c = (RG $m @('commit-tree',$tree,'-p',$main,'-p',$feat,'-F','C:\Users\D\mavis-outlier\tools\_msg_momerge5.txt')).Trim()
RG $m @('update-ref','refs/heads/main',$c,$main) | Out-Null
Write-Output ('push main: ' + (RG $m @('push','origin','main')))
Write-Output ('final main: ' + (RG $m @('rev-parse','main')) + ' | status: [' + (RG $m @('status','--porcelain=v1')) + ']')
