$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\mavis-outlier'
$nl=[string][char]10
RG $m @('add','-A') | Out-Null
$msg = 'closeout 2026-12-10: final git closeout table, report and published HTML view' + $nl + $nl +
'One table covering every repository and branch touched in the last 8 weeks: what was committed,' + $nl +
'where it was pushed, whether it merged, and what is left. 259 branch rows over 37 repositories.' + $nl +
'Also adds the audit tooling used to produce it and the verification/repair scripts.' + $nl +
'No credential-bearing file is included.'
Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_msg_final.txt' -Value $msg -Encoding UTF8
Write-Output (RG $m @('commit','-F','C:\Users\D\mavis-outlier\tools\_msg_final.txt'))
Write-Output ('status: ' + (RG $m @('status','--porcelain=v1')))
Write-Output ('push feature: ' + (RG $m @('push','origin','feature/flow-collider-themes-batch1')))
