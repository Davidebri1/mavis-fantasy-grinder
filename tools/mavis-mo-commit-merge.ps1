$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\mavis-outlier'
$nl=[string][char]10
RG $m @('add','-A') | Out-Null
$msg = 'closeout 2026-12-10: repo audit tooling, memex compliance report refresh and closeout scripts' + $nl + $nl +
'Adds the scripts used for the git closeout audit (branch push-state, working-tree cleanliness,' + $nl +
'credential detection, chain rebuild and byte-dump detection) together with the refreshed memex' + $nl +
'compliance report, its report site and the two report captures.' + $nl +
'No credential-bearing file is included.'
Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_msg_mo.txt' -Value $msg -Encoding UTF8
Write-Output (RG $m @('commit','-F','C:\Users\D\mavis-outlier\tools\_msg_mo.txt'))
Write-Output ('status: ' + (RG $m @('status','--porcelain=v1')))
Write-Output ('push feature: ' + (RG $m @('push','origin','feature/flow-collider-themes-batch1')))

# merge into main
RG $m @('fetch','origin','--prune') | Out-Null
$remoteMain = (RG $m @('rev-parse','origin/main')).Trim()
$localMain = (RG $m @('rev-parse','main')).Trim()
Write-Output ('local main=' + $localMain.Substring(0,8) + ' origin/main=' + $remoteMain.Substring(0,8))
$isAncestor = 0
git -C $m merge-base --is-ancestor $localMain $remoteMain
if ($LASTEXITCODE -eq 0) {
  RG $m @('update-ref','refs/heads/main',$remoteMain,$localMain) | Out-Null
  Write-Output 'main fast-forwarded to origin/main'
} else {
  Write-Output 'main diverged from origin/main - NOT touching it'
}
$tree = RG $m @('merge-tree','--write-tree','--name-only','main','feature/flow-collider-themes-batch1')
Write-Output ('merge-tree result: ' + ($tree -replace "`r?`n",' | '))
