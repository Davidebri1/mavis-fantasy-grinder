$ErrorActionPreference='Continue'
$log='C:\Users\D\mavis-outlier\docs\disk-audit\raw\delete-log.txt'
function L($m){ ((Get-Date -Format 'HH:mm:ss') + '  ' + $m) | Out-File $log -Append -Encoding UTF8 }
$L='C:\Users\D\.minimax\bin\mavis-trash-ce2a51632cca.cmd'
$target='C:\Users\D\.local\share\opencode'
L ('BATCHED DELETE START exists=' + (Test-Path $target))
$CAP=6000
$round=0
while((Test-Path $target) -and $round -lt 40){
  $round++
  $all = @(Get-ChildItem -LiteralPath $target -Recurse -Directory -Force -ErrorAction SilentlyContinue)
  if($all.Count -eq 0){ break }
  # count files per subtree, bottom-up by depth
  $counts=@{}
  foreach($d in $all){ $counts[$d.FullName]=0 }
  $files = @(Get-ChildItem -LiteralPath $target -Recurse -File -Force -ErrorAction SilentlyContinue)
  L ('round ' + $round + ': dirs=' + $all.Count + ' files=' + $files.Count)
  # attribute each file to the deepest directory, then roll up
  $byDir=@{}
  foreach($f in $files){
    $d = $f.DirectoryName
    if(-not $byDir.ContainsKey($d)){ $byDir[$d]=0 }
    $byDir[$d]++
  }
  $sizes=@{}
  foreach($d in $all){ $sizes[$d.FullName]=0 }
  foreach($k in $byDir.Keys){ $sizes[$k] = $byDir[$k] }
  # roll up: deepest first
  $sorted = $all | Sort-Object { $_.FullName.Length } -Descending
  foreach($d in $sorted){
    $p = $d.Parent.FullName
    if($sizes.ContainsKey($p)){ $sizes[$p] = $sizes[$p] + $sizes[$d.FullName] }
  }
  # candidate dirs: subtree size within cap, and parent NOT also a candidate
  $cands = $all | Where-Object { $sizes[$_.FullName] -gt 0 -and $sizes[$_.FullName] -le $CAP }
  $candSet = @{}; foreach($c in $cands){ $candSet[$c.FullName]=$true }
  $final = @($cands | Where-Object { $p=$_.Parent.FullName; -not ($candSet.ContainsKey($p)) } | Sort-Object { $sizes[$_.FullName] } -Descending)
  if($final.Count -eq 0){ $final = @($cands | Sort-Object { $sizes[$_.FullName] } -Descending | Select-Object -First 1) }
  L ('round ' + $round + ': candidates=' + $final.Count + ' files_in_batch=' + (($final | ForEach-Object { $sizes[$_.FullName] } | Measure-Object -Sum).Sum))
  $batches = [System.Collections.ArrayList]::new()
  $cur = [System.Collections.ArrayList]::new(); $curN = 0
  foreach($d in $final){
    $n = $sizes[$d.FullName]
    if($curN + $n -gt $CAP*4 -or $cur.Count -ge 60){ [void]$batches.Add(@($cur)); $cur=[System.Collections.ArrayList]::new(); $curN=0 }
    [void]$cur.Add($d.FullName); $curN += $n
  }
  if($cur.Count -gt 0){ [void]$batches.Add(@($cur)) }
  $bi=0
  foreach($b in $batches){
    $bi++
    $paths = @($b)
    $out = & $L @paths 2>&1
    $ok = @($out | Where-Object { $_ -match 'moved to trash' }).Count
    $fail = @($out | Where-Object { $_ -match 'failed to trash' }).Count
    L ('  batch ' + $bi + '/' + $batches.Count + ' paths=' + $paths.Count + ' moved=' + $ok + ' failed=' + $fail)
    $failed = @($out | Where-Object { $_ -match "failed to trash '" } | ForEach-Object { ($_ -split "'")[1] })
    foreach($f in $failed){ L ('    still there: ' + $f) }
  }
}
L ('BATCHED DELETE END exists=' + (Test-Path $target) + ' Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
if(Test-Path $target){
  $rest=@(Get-ChildItem $target -Recurse -File -Force -ErrorAction SilentlyContinue)
  L ('remaining files=' + $rest.Count + ' bytes=' + (($rest|Measure-Object Length -Sum).Sum))
}
L 'DELETE_DONE'
