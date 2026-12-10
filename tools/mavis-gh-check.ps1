$ErrorActionPreference='SilentlyContinue'
$m='C:\Users\D\mavis-outlier'
Write-Output '--- gh-refresh files tracked? ---'
git -C $m ls-files -- tools/mavis-gh-refresh-1.err tools/mavis-gh-refresh-1.txt
Write-Output '--- gh-refresh err content (secret check) ---'
$e = Get-Content (Join-Path $m 'tools\mavis-gh-refresh-1.err') -Raw -ErrorAction SilentlyContinue
if ($e) {
  $e2 = $e -replace 'gho_[A-Za-z0-9_]+','[TOKEN]' -replace 'gh[pousr]_[A-Za-z0-9_]+','[TOKEN]' -replace '[A-F0-9]{4}-[A-F0-9]{4}-[A-F0-9]{4}-[A-F0-9]{4}-[A-F0-9]{12}','[DEVICE-CODE]'
  Write-Output $e2.Substring(0,[Math]::Min(600,$e2.Length))
}
Write-Output '--- txt file ---'
$t = Get-Content (Join-Path $m 'tools\mavis-gh-refresh-1.txt') -Raw -ErrorAction SilentlyContinue
if ($t) { Write-Output (($t -replace 'gho_[A-Za-z0-9_]+','[TOKEN]') -replace "`r?`n",' | ') }
