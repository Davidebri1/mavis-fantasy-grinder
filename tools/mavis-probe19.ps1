$ErrorActionPreference='SilentlyContinue'
$p='C:\Users\D\mavis-outlier'
'=== HEAD dev/ file list (first 30) ==='
$head=@(& git -C $p ls-tree -r --name-only HEAD dev/)
Write-Output ('  count=' + $head.Count)
$head | Select-Object -First 30
'=== on-disk files under mavis-flow-library (recursive) ==='
$fl=Get-ChildItem ($p+'\mavis-flow-library') -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName.Replace($p+'\mavis-flow-library\','') }
Write-Output ('  count=' + $fl.Count)
$fl
'=== do the deleted dev/ basenames appear under mavis-flow-library or .scratch or tmp ? ==='
$del=@(& git -C $p status --porcelain | Where-Object { $_ -like ' D*' } | ForEach-Object { Split-Path $_.Substring(3).Trim() -Leaf })
$disk=@(Get-ChildItem ($p+'\mavis-flow-library'),($p+'\.scratch'),($p+'\tmp'),($p+'\mavis-market-poster-restore') -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
$matched=@($del | Where-Object { $disk -contains $_ })
Write-Output ('  deleted basenames=' + $del.Count + ' matched on disk=' + $matched.Count)
$matched | Select-Object -First 25
'=== git log: what did ee1773e do to dev/ ? ==='
& git -C $p show --stat --oneline ee1773e -- dev/ | Select-Object -First 12
& git -C $p show --stat --oneline ee7d291 | Select-Object -First 12