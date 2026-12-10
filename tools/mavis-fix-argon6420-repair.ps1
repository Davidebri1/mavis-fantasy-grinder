$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$a='C:\Users\D\Documents\collider_flutter_ARGON_6420'
$path='third_party/memex/lib/data/services/gemini_auth_service.dart'
$good='a779ee77dab35bb80eb6e2413727d12420def01e'
$msgFile='C:\Users\D\mavis-outlier\tools\_msg_repair.txt'
$parent=(RG $a @('rev-parse','origin/feature/mavis-memex-dropin')).Trim()
Write-Output ('parent(remote tip) = ' + $parent)
Write-Output ('parent blob = ' + (RG $a @('rev-parse',($parent + ':' + $path))))
$idx = Join-Path $env:TEMP ('mavis_idx_' + [System.Guid]::NewGuid().ToString('N'))
$env:GIT_INDEX_FILE = $idx
RG $a @('read-tree',$parent) | Out-Null
RG $a @('update-index','--add','--cacheinfo',('100644,' + $good + ',' + $path)) | Out-Null
$tree=(RG $a @('write-tree')).Trim()
$c=(RG $a @('commit-tree',$tree,'-p',$parent,'-F',$msgFile)).Trim()
Remove-Item $idx -Force -ErrorAction SilentlyContinue
$env:GIT_INDEX_FILE=$null
Write-Output ('new commit = ' + $c)
Write-Output ('new commit blob = ' + (RG $a @('rev-parse',($c + ':' + $path))))
Write-Output ('push: ' + (RG $a @('push','origin',($c + ':refs/heads/feature/mavis-memex-dropin'))))
$oldHead=(RG $a @('rev-parse','HEAD')).Trim()
RG $a @('update-ref','refs/heads/feature/mavis-memex-dropin',$c,$oldHead) | Out-Null
RG $a @('reset','--quiet') | Out-Null
Write-Output ('local HEAD = ' + (RG $a @('rev-parse','HEAD')))
Write-Output ('local HEAD blob = ' + (RG $a @('rev-parse',('HEAD:' + $path))))
Write-Output 'status:'
Write-Output (RG $a @('status','--porcelain=v1'))
