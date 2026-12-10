$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }
$m='C:\Users\D\mavis-outlier'
Write-Output ('branch: ' + (RG $m @('branch','--show-current')))
Write-Output ('upstream: ' + (RG $m @('rev-parse','--abbrev-ref','--symbolic-full-name','@{u}')))
Write-Output ('remotes: ' + (RG $m @('remote','-v')))
Write-Output ('existing .gitignore:')
Get-Content (Join-Path $m '.gitignore') -ErrorAction SilentlyContinue
Write-Output ('ahead/behind: ' + (RG $m @('rev-list','--left-right','--count','origin/main...main')))
