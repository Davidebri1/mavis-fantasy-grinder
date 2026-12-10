$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\Documents\collider-source-Mimo'
$path='third_party/memex/lib/data/services/gemini_auth_service.dart'
$good='a779ee77dab35bb80eb6e2413727d12420def01e'
$msgFile='C:\Users\D\mavis-outlier\tools\_msg_repair.txt'
# 1. align the preservation branch with the repair already published
RG $m @('fetch','origin') | Out-Null
$remoteTip = (RG $m @('rev-parse','origin/closeout/20261210-collider-source-main-preserved')).Trim()
$localTip = (RG $m @('rev-parse','closeout/20261210-collider-source-main-preserved')).Trim()
Write-Output ("preservation branch local=" + $localTip.Substring(0,8) + " remote=" + $remoteTip.Substring(0,8))
git -C $m merge-base --is-ancestor $localTip $remoteTip
if ($LASTEXITCODE -eq 0) {
  RG $m @('update-ref','refs/heads/closeout/20261210-collider-source-main-preserved',$remoteTip,$localTip) | Out-Null
  Write-Output '  local branch fast-forwarded to the published repair'
}
# 2. repair local main (local only, never pushed)
$mainTip = (RG $m @('rev-parse','main')).Trim()
$idx = Join-Path $env:TEMP ('mavis_idx_' + [System.Guid]::NewGuid().ToString('N'))
$env:GIT_INDEX_FILE = $idx
RG $m @('read-tree',$mainTip) | Out-Null
RG $m @('update-index','--add','--cacheinfo',('100644,' + $good + ',' + $path)) | Out-Null
$tree = (RG $m @('write-tree')).Trim()
$c = (RG $m @('commit-tree',$tree,'-p',$mainTip,'-F',$msgFile)).Trim()
Remove-Item $idx -Force -ErrorAction SilentlyContinue
$env:GIT_INDEX_FILE=$null
RG $m @('update-ref','refs/heads/main',$c,$mainTip) | Out-Null
Write-Output ('  local main repaired: ' + $mainTip.Substring(0,8) + ' -> ' + $c.Substring(0,8) + ' (local only, not pushed)')
Write-Output ('  main blob now: ' + (RG $m @('rev-parse',('main:' + $path))))
Write-Output ('  status: ' + (RG $m @('status','--porcelain=v1')))
