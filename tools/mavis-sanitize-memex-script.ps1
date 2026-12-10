$ErrorActionPreference='Stop'
$f='C:\Users\D\mavis-outlier\tools\mavis-fix-memex-secret.ps1'
$t=[IO.File]::ReadAllText($f)
$old = @'
const _clientId =
    'REDACTED_CLIENT_ID.apps.googleusercontent.com';
const _clientSecret = 'REDACTED_CLIENT_SECRET';
'@
$new = @'
const _clientId =
    'REDACTED_CLIENT_ID.apps.googleusercontent.com';
const _clientSecret = 'REDACTED_CLIENT_SECRET';
'@
if(-not $t.Contains($old)){ Write-Output 'PATTERN NOT FOUND'; exit 1 }
$t = $t.Replace($old,$new)
$t = $t.Replace('REDACTED_CLIENT_SECRET','REDACTED_CLIENT_SECRET')
$t = $t.Replace('REDACTED_CLIENT_ID','REDACTED_CLIENT_ID')
[IO.File]::WriteAllText($f,$t,(New-Object System.Text.UTF8Encoding($false)))
Write-Output 'SANITIZED'
$chk=[IO.File]::ReadAllText($f)
Write-Output ('remaining GOCSPX literals: ' + [regex]::Matches($chk,'GOCSPX-[A-Za-z0-9_-]{10,}').Count)