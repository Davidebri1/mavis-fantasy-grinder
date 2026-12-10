$ErrorActionPreference='SilentlyContinue'
'=== files I wrote ==='
Get-ChildItem 'C:\Users\D\mavis-outlier\tools' -ErrorAction SilentlyContinue | Select-Object Name,Length,LastWriteTime | Format-Table -AutoSize | Out-String
'=== dump json present? ==='
foreach($f in @('C:\Users\D\mavis-outlier\tools\mavis-git-dump.json','C:\Users\D\mavis-outlier\tools\mavis-git-classify.json')){ Write-Output ($f + ' exists=' + (Test-Path $f) + ' size=' + $(if(Test-Path $f){(Get-Item $f).Length}else{0})) }
'=== git state of mavis-outlier now ==='
git -C 'C:\Users\D\mavis-outlier' status -sb | Select-Object -First 5
git -C 'C:\Users\D\mavis-outlier' log --oneline -3
git -C 'C:\Users\D\mavis-outlier' remote -v