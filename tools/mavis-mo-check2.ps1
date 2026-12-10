$ErrorActionPreference='SilentlyContinue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\mavis-outlier'
Write-Output ('main        = ' + (RG $m @('rev-parse','main')))
Write-Output ('origin/main = ' + (RG $m @('rev-parse','origin/main')))
Write-Output ('feature     = ' + (RG $m @('rev-parse','feature/flow-collider-themes-batch1')))
Write-Output ('origin/feat = ' + (RG $m @('rev-parse','origin/feature/flow-collider-themes-batch1')))
Write-Output '--- log main ---'
Write-Output (RG $m @('log','--oneline','-4','main'))
Write-Output '--- log origin/main ---'
Write-Output (RG $m @('log','--oneline','-4','origin/main'))
Write-Output '--- log feature ---'
Write-Output (RG $m @('log','--oneline','-3','feature/flow-collider-themes-batch1'))
Write-Output ('status: ' + (RG $m @('status','--porcelain=v1')).Substring(0,600))
