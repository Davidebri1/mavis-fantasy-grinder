$ErrorActionPreference='Continue'
$log='C:\Users\D\mavis-outlier\docs\disk-audit\raw\delete-log.txt'
function L($m){ ((Get-Date -Format 'HH:mm:ss') + '  ' + $m) | Out-File $log -Append -Encoding UTF8 }
$target='C:\Users\D\.local\share\opencode'
L ('before: exists=' + (Test-Path $target) + ' Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
$sw=[Diagnostics.Stopwatch]::StartNew()
$out = & 'C:\Users\D\.minimax\bin\mavis-trash.cmd' $target 2>&1
$code=$LASTEXITCODE
foreach($o in $out){ L ('trash: ' + $o) }
L ('trash exit=' + $code + ' sec=' + [math]::Round($sw.Elapsed.TotalSeconds,1))
L ('after: exists=' + (Test-Path $target) + ' Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
if(Test-Path $target){
  $rest = Get-ChildItem $target -Recurse -File -Force -ErrorAction SilentlyContinue
  L ('remaining files=' + $rest.Count + ' bytes=' + (($rest|Measure-Object Length -Sum).Sum))
}
L 'DELETE_DONE'
