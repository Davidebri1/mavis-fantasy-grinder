$ErrorActionPreference='SilentlyContinue'
'=== reclaim MY OWN temp chrome profiles (capture artifacts, regenerable) ==='
$wt='C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone'
foreach($d in @('artifacts\qa\.chrome-before','artifacts\qa\.chrome')){
  $p=Join-Path $wt $d
  if(Test-Path $p){ $s=(Get-ChildItem $p -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; Write-Output ('  ' + $d + ' = ' + [math]::Round($s/1MB,1) + ' MB') }
}
'=== case-SENSITIVE secret rescan of the two AWS candidates ==='
$files=@('C:\Users\D\Documents\collider_flutter__COS_release_20260929\main.dart.js','C:\Users\D\Documents\Collider_source_v8.4\Collider Source COS\docs\screens\ticker-gallery.html')
foreach($f in $files){
  $c=[System.IO.File]::ReadAllText($f)
  $m=[regex]::Match($c,'AKIA[0-9A-Z]{16}')
  Write-Output ('  ' + (Split-Path $f -Leaf) + ' case-sensitive AKIA match success=' + $m.Success)
  $m2=[regex]::Match($c,'(?i)akia[0-9a-z]{16}')
  Write-Output ('     ignorecase match=' + $m2.Success + ' token=' + $(if($m2.Success){$m2.Value.Substring(0,[Math]::Min(24,$m2.Value.Length))}else{''}))
}
'=== Bunny task artifacts dir ==='
$bt='C:\Users\D\.minimax\bunny\spaces\Collider-closeout-2879b8d8-81bd-4722-b706-9f3d101b4e66'
Test-Path $bt
Get-ChildItem $bt -Recurse -Depth 2 -ErrorAction SilentlyContinue | Select-Object -First 25 FullName | Out-String
'=== .gitignore tracked? ==='
git -C 'C:\Users\D\mavis-outlier' ls-files --error-unmatch .gitignore 2>&1 | Out-String
'=== gtoons untracked bytes ==='
$g='C:\Users\D\Documents\gtoons'
$tot=0
foreach($s in (& git -C $g status --porcelain | Where-Object { $_ -like '?? *' })){ $f=Join-Path $g ($s.Substring(3).Trim()); if(Test-Path $f){ if((Get-Item $f).PSIsContainer){ $tot+=(Get-ChildItem $f -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum } else { $tot+=(Get-Item $f).Length } } }
Write-Output ('  gtoons untracked total = ' + [math]::Round($tot/1MB,1) + ' MB')