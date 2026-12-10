$ErrorActionPreference='SilentlyContinue'
$p='C:\Users\D\mavis-outlier'
'=== is dev/ referenced by remaining tracked files? ==='
$refs=@(& git -C $p grep -l -I 'dev/mavis-' -- '*.md' '*.yml' '*.yaml' '*.json' '*.mjs' '*.py' '*.ts' '*.tsx' 2>$null | Select-Object -First 15)
$refs
'=== docs that describe the dev/ folder purpose ==='
Select-String -Path ($p+'\docs\*.md') -Pattern 'dev/' -ErrorAction SilentlyContinue | Select-Object -First 8 | ForEach-Object { (Split-Path $_.Path -Leaf) + ':' + $_.LineNumber + ': ' + $_.Line.Trim().Substring(0,[Math]::Min(150,$_.Line.Trim().Length)) }
'=== .mavis/canvas-assets nature ==='
Get-ChildItem ($p+'\.mavis\canvas-assets') -Recurse -File -Force -ErrorAction SilentlyContinue | Select-Object -First 8 Name,Length | Out-String
'=== .worktrees content ==='
Get-ChildItem ($p+'\.worktrees') -Force -ErrorAction SilentlyContinue | Select-Object Name | Out-String
'=== gtoons untracked bytes (safe loop) ==='
$g='C:\Users\D\Documents\gtoons'
$lst=& git -C $g status --porcelain
$u=@(); foreach($s in $lst){ if($s -like '?? *'){ $u += $s.Substring(3).Trim() } }
Write-Output ('  untracked count=' + $u.Count)
$tot=0L; foreach($f in $u){ $q=Join-Path $g $f; if(Test-Path -LiteralPath $q){ $it=Get-Item -LiteralPath $q -Force; if($it.PSIsContainer){ $tot += (Get-ChildItem $q -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum } else { $tot += $it.Length } } }
Write-Output ('  untracked bytes=' + [math]::Round($tot/1MB,1) + ' MB')
'=== free space ==='
Get-CimInstance Win32_LogicalDisk | Select-Object DeviceID,@{n='FreeGB';e={[math]::Round($_.FreeSpace/1GB,2)}} | Format-Table -AutoSize | Out-String