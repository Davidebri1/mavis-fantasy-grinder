
$ErrorActionPreference='Continue'
function Section([string]$t){ Write-Output ("=== " + $t + " ===") }

Section "mavis-chrome-alias UD breakdown (top 12 dirs)"
$base='C:\Users\D\mavis-outlier\mavis-chrome-alias\UD'
if(Test-Path $base){
  Get-ChildItem -LiteralPath $base -Force -ErrorAction SilentlyContinue | ForEach-Object {
    $sz = 0
    if($_.PSIsContainer){ Get-ChildItem -LiteralPath $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object { $sz += $_.Length } } else { $sz = $_.Length }
    [pscustomobject]@{ Name=$_.Name; MB=[math]::Round($sz/1MB,1) }
  } | Sort-Object MB -Descending | Select-Object -First 12 | Format-Table -AutoSize | Out-String -Width 100
}
Section "references to mavis-chrome-alias inside the repo (tracked files)"
& git -C 'C:\Users\D\mavis-outlier' grep -n -F -- 'mavis-chrome-alias' 2>$null | Select-Object -First 8
Write-Output "-- references in untracked tools/ --"
Select-String -Path 'C:\Users\D\mavis-outlier\tools\*.ps1','C:\Users\D\mavis-outlier\*.ps1' -Pattern 'mavis-chrome-alias' -SimpleMatch -ErrorAction SilentlyContinue | Select-Object -First 8 Path,LineNumber,Line | Format-Table -AutoSize | Out-String -Width 160

Section "live build processes right now"
Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'chrome|dart|flutter|python' } | Select-Object Name,ProcessId,@{n='cmd';e={$_.CommandLine.Substring(0,[math]::Min(150,$_.CommandLine.Length))}} | Format-Table -AutoSize | Out-String -Width 200

Section "chrome profile dirs present for QA"
foreach($d in @(
 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone\artifacts\qa',
 'C:\Users\D\Documents\gauntlet')){
  if(Test-Path $d){
    Get-ChildItem -LiteralPath $d -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -like '.chrome*' -or $_.Name -like '.tmp*' } | ForEach-Object {
      $sz=0; Get-ChildItem -LiteralPath $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object { $sz += $_.Length }
      Write-Output ("  " + $_.FullName + " = " + [math]::Round($sz/1MB,1) + " MB")
    }
  }
}
