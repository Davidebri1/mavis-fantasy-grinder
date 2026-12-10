$ErrorActionPreference='Continue'
$log='C:\Users\D\mavis-outlier\docs\disk-audit\raw\delete-log.txt'
function L($m){ ((Get-Date -Format 'HH:mm:ss') + '  ' + $m) | Out-File $log -Append -Encoding UTF8 }
$L='C:\Users\D\.minimax\bin\mavis-trash-ce2a51632cca.cmd'
$target='C:\Users\D\.local\share\opencode'
L ('BATCHED DELETE v3 START Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
$CAP=8000
$round=0
while((Test-Path $target) -and $round -lt 60){
  $round++
  $all = @(Get-ChildItem -LiteralPath $target -Recurse -Directory -Force -ErrorAction SilentlyContinue)
  if($all.Count -eq 0){ break }
  $files = @(Get-ChildItem -LiteralPath $target -Recurse -File -Force -ErrorAction SilentlyContinue)
  L ('round ' + $round + ': dirs=' + $all.Count + ' files=' + $files.Count + ' Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
  $byDir=@{}
  foreach($f in $files){ $d=$f.DirectoryName; if(-not $byDir.ContainsKey($d)){ $byDir[$d]=0 }; $byDir[$d]++ }
  $sizes=@{}
  foreach($d in $all){ $sizes[$d.FullName]=0 }
  foreach($k in $byDir.Keys){ if($sizes.ContainsKey($k)){ $sizes[$k]=$byDir[$k] } }
  foreach($d in ($all | Sort-Object { $_.FullName.Length } -Descending)){ $p=$d.Parent.FullName; if($sizes.ContainsKey($p)){ $sizes[$p] = $sizes[$p] + $sizes[$d.FullName] } }
  $cands = @($all | Where-Object { $sizes[$_.FullName] -gt 0 -and $sizes[$_.FullName] -le $CAP })
  $candSet=@{}; foreach($c in $cands){ $candSet[$c.FullName]=$true }
  $final = @($cands | Where-Object { -not ($candSet.ContainsKey($_.Parent.FullName)) } | Sort-Object { $sizes[$_.FullName] } -Descending)
  if($final.Count -eq 0){ $final = @($cands | Sort-Object { $sizes[$_.FullName] } -Descending | Select-Object -First 8) }
  L ('round ' + $round + ': candidates=' + $final.Count + ' files=' + (($final | ForEach-Object { $sizes[$_.FullName] } | Measure-Object -Sum).Sum))
  $batches = @(); $cur = @(); $curN = 0
  foreach($d in $final){
    $n = $sizes[$d.FullName]
    if(($curN + $n -gt ($CAP * 8)) -or $cur.Count -ge 25){ $batches += ,@($cur); $cur=@(); $curN=0 }
    $cur += $d.FullName; $curN += $n
  }
  if($cur.Count -gt 0){ $batches += ,@($cur) }
  $bi=0
  foreach($b in $batches){
    $bi++
    $paths=@($b)
    $out = & $L @paths 2>&1
    $moved = @($out | Where-Object { $_ -match 'moved to trash' }).Count
    $failed = @($out | Where-Object { $_ -match 'failed to trash' }).Count
    L ('  batch ' + $bi + '/' + $batches.Count + ' paths=' + $paths.Count + ' moved=' + $moved + ' failed=' + $failed + ' Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
    foreach($f in @($out | Where-Object { $_ -match "failed to trash '" } | ForEach-Object { ($_ -split "'")[1] })){ L ('    still there: ' + $f) }
  }
}
L ('BATCHED DELETE v3 END exists=' + (Test-Path $target) + ' Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
if(Test-Path $target){ $rest=@(Get-ChildItem $target -Recurse -File -Force -ErrorAction SilentlyContinue); L ('remaining files=' + $rest.Count + ' MB=' + [math]::Round((($rest|Measure-Object Length -Sum).Sum)/1MB,1)) }
L 'DELETE3_DONE'
