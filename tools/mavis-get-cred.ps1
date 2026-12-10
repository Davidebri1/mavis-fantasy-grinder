$ErrorActionPreference='Continue'
$inFile = Join-Path $env:TEMP 'mavis-cred-in.txt'
$outFile = Join-Path $env:TEMP 'mavis-cred-out.txt'
$errFile = Join-Path $env:TEMP 'mavis-cred-err.txt'
[IO.File]::WriteAllText($inFile, "protocol=https`nhost=x-access-token@github.com`n`n")
$p = Start-Process -FilePath 'git' -ArgumentList @('credential','fill') -RedirectStandardInput $inFile -RedirectStandardOutput $outFile -RedirectStandardError $errFile -PassThru -NoNewWindow
$p.WaitForExit(15000) | Out-Null
$txt = Get-Content $outFile -ErrorAction SilentlyContinue
$tok = $null
foreach($l in $txt){ if($l -match '^password=(.+)$'){ $tok = $Matches[1].Trim() } }
if(-not $tok){
  Write-Output 'NO TOKEN'
  $txt | ForEach-Object { if($_ -match '^password='){ 'password=***' } else { $_ } }
  Get-Content $errFile -ErrorAction SilentlyContinue | Select-Object -First 3
} else {
  Write-Output ('token len=' + $tok.Length)
  $hdr = @{ Authorization = "Bearer $tok"; 'User-Agent'='mavis-closeout' }
  try { $u = Invoke-RestMethod -Uri 'https://api.github.com/user' -Headers $hdr -TimeoutSec 25; Write-Output ('user: ' + $u.login + ' type=' + $u.type) } catch { Write-Output ('api error: ' + $_.Exception.Message) }
}