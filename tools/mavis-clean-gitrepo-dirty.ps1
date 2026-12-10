$ErrorActionPreference='Continue'
function RG([string]$repo,[string[]]$argv){ $o = & git -C $repo @argv 2>&1; return ($o | Out-String).Trim() }

# ---------- push_8474_clean_v3 ----------
$p1='C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3'
Write-Output '===== push_8474_clean_v3 ====='
$gi = Join-Path $p1 '.gitignore'
$existing = Get-Content $gi -Raw -ErrorAction SilentlyContinue
$add = @'
# credential-bearing files kept out of the repository (closeout 2026-12-10)
tools/collider_config.py
web/configurator.html
'@
if ($existing -notmatch 'collider_config.py') {
  Set-Content -Path $gi -Value ($existing.TrimEnd() + $add) -Encoding UTF8 -NoNewline
}
Write-Output ('gitignore now: ' + ((Get-Content $gi -Raw) -replace "`r?`n",' | '))
RG $p1 @('add','--','.gitignore') | Out-Null
$msg='closeout 2026-12-10: ignore the credential-bearing local config files' + [string][char]10 + [string][char]10 +
'tools/collider_config.py and web/configurator.html hold live API keys. They stay on disk as local' + [string][char]10 +
'files and are deliberately not committed.'
Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_msg_p8474.txt' -Value $msg -Encoding UTF8
Write-Output (RG $p1 @('commit','-F','C:\Users\D\mavis-outlier\tools\_msg_p8474.txt'))
Write-Output ('status: ' + (RG $p1 @('status','--porcelain=v1')))
$br = (RG $p1 @('branch','--show-current')).Trim()
Write-Output ('push ' + $br + ': ' + (RG $p1 @('push','origin',$br)))

# ---------- collider_unified_7423 ----------
$p2='C:\Users\D\Documents\collider_unified_7423'
Write-Output '===== collider_unified_7423 ====='
$gi2 = Join-Path $p2 '.gitignore'
if (-not (Test-Path $gi2)) {
  Set-Content -Path $gi2 -Value ('# credential-bearing local config files kept out of the repository (closeout 2026-12-10)' + [string][char]10 + 'tools/collider_config.py' + [string][char]10 + 'web/configurator.html') -Encoding UTF8
} else {
  $ex = Get-Content $gi2 -Raw
  if ($ex -notmatch 'collider_config.py') { Add-Content -Path $gi2 -Value ('tools/collider_config.py' + [string][char]10 + 'web/configurator.html') }
}
RG $p2 @('add','--','.gitignore') | Out-Null
$msg2='closeout 2026-12-10: ignore the credential-bearing local config files' + [string][char]10 + [string][char]10 +
'tools/collider_config.py and web/configurator.html hold live API keys. They stay on disk as local' + [string][char]10 +
'files and are deliberately not committed.'
Set-Content -Path 'C:\Users\D\mavis-outlier\tools\_msg_u7423.txt' -Value $msg2 -Encoding UTF8
Write-Output (RG $p2 @('commit','-F','C:\Users\D\mavis-outlier\tools\_msg_u7423.txt'))
Write-Output ('status: ' + (RG $p2 @('status','--porcelain=v1')))
Write-Output ('remotes: ' + (RG $p2 @('remote','-v')))
