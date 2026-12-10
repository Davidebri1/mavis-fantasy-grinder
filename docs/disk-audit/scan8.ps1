
$ErrorActionPreference='SilentlyContinue'
$Dest='C:\Users\D\mavis-outlier\docs\disk-audit\_sizetmp'
function Get-DirSize($p){
  if(-not (Test-Path -LiteralPath $p)){ return -1 }
  $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
  foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ return [int64]$Matches[1] } }
  return -1
}
function Sz($d){ if($d -lt 0){0}else{$d} }
Write-Output "=== AGGREGATE BY ARTIFACT CLASS under C:\Users\D\Documents ==="
$dirs = Get-ChildItem -LiteralPath 'C:\Users\D\Documents' -Directory -Recurse -Depth 6 -Force -ErrorAction SilentlyContinue
$classes = @{
  'build'        = $dirs | Where-Object { $_.Name -eq 'build' }
  'build/web'    = $dirs | Where-Object { $_.Name -eq 'web' -and $_.Parent.Name -eq 'build' }
  '.dart_tool'   = $dirs | Where-Object { $_.Name -eq '.dart_tool' }
  'node_modules' = $dirs | Where-Object { $_.Name -eq 'node_modules' }
  '.worktrees'   = $dirs | Where-Object { $_.Name -eq '.worktrees' }
  'test_cache'   = $dirs | Where-Object { $_.Name -eq 'test_cache' }
}
foreach($k in @('buildweb','build','.dart_tool','node_modules','.worktrees','test_cache')){
  $list = $classes[$k]
  $jobs=@()
  foreach($a in $list){
    $jobs += Start-Job -ScriptBlock { param($p,$Dest)
      $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
      $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
      [pscustomobject]@{P=$p;B=$b} } -ArgumentList $a.FullName,$Dest
  }
  $res = $jobs | Wait-Job | Receive-Job
  $jobs | Remove-Job -Force
  $tot = ($res | Measure-Object -Property B -Sum).Sum
  '{0,-16} {1,6} dirs  {2,12:N1} MB' -f $k, $res.Count, ($tot/1MB)
}
Write-Output ""
Write-Output "=== COLLIDER-NAMED TOP-LEVEL TREES under Documents ==="
$col = Get-ChildItem -LiteralPath 'C:\Users\D\Documents' -Directory -Force -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -match 'collider|Collider|The_Seer|glm533|flash|argon|ARGON|unified' }
$jobs=@()
foreach($a in $col){
  $jobs += Start-Job -ScriptBlock { param($p,$Dest)
    $o = & robocopy $p $Dest /L /S /BYTES /NJH /NFL /NDL /NP /R:0 /W:0 /XJ 2>$null
    $b=-1; foreach($l in $o){ if($l -match 'Bytes\s*:\s*([0-9]+)'){ $b=[int64]$Matches[1]; break } }
    [pscustomobject]@{P=$p;B=$b} } -ArgumentList $a.FullName,$Dest
}
$res = $jobs | Wait-Job | Receive-Job
$jobs | Remove-Job -Force
$res | Sort-Object B -Descending | ForEach-Object { '{0,12:N1} MB | {1}' -f ($_.B/1MB), $_.P }
$sum = ($res | Measure-Object -Property B -Sum).Sum
'TOTAL Collider-family trees: {0:N1} MB across {1} trees' -f ($sum/1MB), $res.Count
Write-Output ""
Write-Output "=== F: DRIVE ==="
Get-ChildItem -LiteralPath 'F:\' -Force -ErrorAction SilentlyContinue | Select-Object Mode,Name,@{n='MB';e={if(-not $_.PSIsContainer){[math]::Round($_.Length/1MB,1)}}} | Format-Table -AutoSize | Out-String -Width 120
Write-Output 'DONE'
