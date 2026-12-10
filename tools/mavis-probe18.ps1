$ErrorActionPreference='SilentlyContinue'
function D($p){ if(Test-Path $p){ $s=(Get-ChildItem $p -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; [math]::Round($s/1MB,1) } else { 'NA' } }
'=== mavis-outlier untracked detail ==='
$p='C:\Users\D\mavis-outlier'
foreach($d in @('.mavis\canvas-assets','mavis-flow-library\library','mavis-flow-library\out','mavis-flow-library\work','mavis-market-poster-restore','docs\disk-audit\raw','docs\mavis-collider-comparison-2026-12-05','docs\mavis-collider-evaluation-aggregate-2026-12-06','tools','tmp','.scratch','.worktrees','mavis-chrome-alias')){ Write-Output ('  ' + $d + ' = ' + (D (Join-Path $p $d)) + ' MB') }
'=== mavis-outlier dev/ where did it go: search only likely roots ==='
foreach($root in @('C:\Users\D\mavis-outlier\mavis-flow-library','C:\Users\D\mavis-outlier\mavis-market-poster-restore','C:\Users\D\mavis-outlier\.mavis','C:\Users\D\Documents\mavis-fantasy-grinder','C:\Users\D\Documents\mavis')){
  $hit=Get-ChildItem $root -Recurse -Filter 'mavis-csv-sample.mjs' -Force -ErrorAction SilentlyContinue | Select-Object -First 1
  Write-Output ('  ' + $root + ' -> ' + $(if($hit){$hit.FullName}else{'not found'}))
}
'=== Mimo untracked detail ==='
$m='C:\Users\D\Documents\collider-source-Mimo'
foreach($d in @('assets\figma_ref','assets\fonts','docs','lib\features\smartgen\services','tools','.worktrees')){ Write-Output ('  ' + $d + ' = ' + (D (Join-Path $m $d)) + ' MB') }
'=== premium-market worktree untracked detail ==='
$w='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
foreach($d in @('artifacts\qa','tool')){ Write-Output ('  ' + $d + ' = ' + (D (Join-Path $w $d)) + ' MB') }
Get-ChildItem (Join-Path $w 'artifacts\qa') -Force | ForEach-Object { Write-Output ('    ' + $_.Name + ' = ' + (D $_.FullName) + ' MB') }
'=== gtoons: untracked png count + total, and tracked png total ==='
$g='C:\Users\D\Documents\gtoons'
$u=@(& git -C $g status --porcelain | Where-Object { $_ -like '?? *' } | ForEach-Object { $_.Substring(3).Trim() })
Write-Output ('  untracked entries=' + $u.Count)
$tot=0; foreach($f in $u){ $q=Join-Path $g $f; if(Test-Path $q){ $tot+=(Get-Item $q).Length } }
Write-Output ('  untracked bytes=' + [math]::Round($tot/1MB,1) + ' MB')
'=== ARGON_6420 assets/themes ==='
Write-Output ('  ' + (D 'C:\Users\D\Documents\collider_flutter_ARGON_6420\assets\themes') + ' MB')
'=== free space now ==='
Get-CimInstance Win32_LogicalDisk | Select-Object DeviceID,@{n='FreeGB';e={[math]::Round($_.FreeSpace/1GB,2)}} | Format-Table -AutoSize | Out-String