
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== fix branch current state (is sibling session still moving it?) ==="
& git -C $m log --oneline -4 fix/premium-market-phone-layout
Write-Output "-- local vs origin for fix branch --"
& git -C $m rev-list --left-right --count origin/fix/premium-market-phone-layout...fix/premium-market-phone-layout 2>$null
Write-Output "-- fetch to be sure --"
& git -C $m fetch origin 2>&1 | Select-Object -First 3
& git -C $m rev-parse origin/fix/premium-market-phone-layout
& git -C $m rev-parse fix/premium-market-phone-layout
Write-Output ""
Write-Output "=== is sibling session still active in the worktree? ==="
Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'dart|flutter|chrome' } | Select-Object -First 5 Name,ProcessId,@{n='cmd';e={$_.CommandLine.Substring(0,[math]::Min(110,$_.CommandLine.Length))}} | Format-Table -AutoSize | Out-String -Width 160
Write-Output "-- newest file writes in the premium worktree --"
Get-ChildItem 'C:\Users\D\Documents\collider-source-Mimo\.worktrees\premium-market-phone' -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\.git\\' -and $_.FullName -notmatch '\\build\\' -and $_.FullName -notmatch '\\.dart_tool\\' -and $_.FullName -notmatch '\\.chrome' } | Sort-Object LastWriteTime -Descending | Select-Object -First 5 LastWriteTime,Name | Format-Table -AutoSize | Out-String
Write-Output ("NOW: " + (Get-Date -Format 'HH:mm:ss'))
