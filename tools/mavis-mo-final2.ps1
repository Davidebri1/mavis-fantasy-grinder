$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\mavis-outlier'
$nl=[string][char]10
$gi = Join-Path $m '.gitignore'
$ex = Get-Content $gi -Raw
if ($ex -notmatch 'closeout-report/') { Add-Content -Path $gi -Value ('# Staging copy of the published closeout report (build output)' + $nl + 'closeout-report/') }
RG $m @('add','-A') | Out-Null
$msg = 'closeout 2026-12-10: closeout report staging scripts and build-output ignore' + $nl + $nl +
'Adds the deploy staging and verification scripts and keeps the publish staging folder out of git.'
Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_msg_staging.txt' -Value $msg -Encoding UTF8
Write-Output (RG $m @('commit','-F','C:\Users\D\mavis-outlier\tools\_msg_staging.txt'))
Write-Output ('status: ' + (RG $m @('status','--porcelain=v1')))
Write-Output ('push feature: ' + (RG $m @('push','origin','feature/flow-collider-themes-batch1')))
# merge into main
RG $m @('fetch','origin','--prune') | Out-Null
$main = (RG $m @('rev-parse','main')).Trim()
$feat = (RG $m @('rev-parse','feature/flow-collider-themes-batch1')).Trim()
$remoteMain = (RG $m @('rev-parse','origin/main')).Trim()
if ($main -ne $remoteMain) {
  git -C $m merge-base --is-ancestor $main $remoteMain
  if ($LASTEXITCODE -eq 0) { RG $m @('update-ref','refs/heads/main',$remoteMain,$main) | Out-Null; $main = $remoteMain }
}
$tree = ([string](RG $m @('merge-tree','--write-tree',$main,$feat))).Trim()
$msg2 = 'Merge branch ''feature/flow-collider-themes-batch1'' into main' + $nl + $nl +
'closeout 2026-12-10: closeout report staging scripts and build-output ignore.'
Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_msg_momerge3.txt' -Value $msg2 -Encoding UTF8
$c = (RG $m @('commit-tree',$tree,'-p',$main,'-p',$feat,'-F','C:\Users\D\mavis-outlier\tools\_msg_momerge3.txt')).Trim()
RG $m @('update-ref','refs/heads/main',$c,$main) | Out-Null
Write-Output ('push main: ' + (RG $m @('push','origin','main')))
Write-Output ('final local main: ' + (RG $m @('rev-parse','main')))
