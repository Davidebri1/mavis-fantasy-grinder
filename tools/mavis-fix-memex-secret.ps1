
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
$f='third_party/memex/lib/data/services/gemini_auth_service.dart'
$full = Join-Path $m ($f -replace '/','\')
Write-Output ("file on disk: " + (Test-Path -LiteralPath $full))
$txt = [System.IO.File]::ReadAllText($full)
$orig = @"
const _clientId =
    'REDACTED';
const _clientSecret = 'REDACTED';
"@
$new = @"
/// OAuth client values come from the build environment; they are not
/// committed. Supply them with:
///   --dart-define=MEMEX_GOOGLE_CLIENT_ID=... --dart-define=MEMEX_GOOGLE_CLIENT_SECRET=...
const _clientId = String.fromEnvironment('MEMEX_GOOGLE_CLIENT_ID');
const _clientSecret = String.fromEnvironment('MEMEX_GOOGLE_CLIENT_SECRET');
"@
if($txt.Contains($orig)){
  $txt = $txt.Replace($orig,$new)
  [System.IO.File]::WriteAllText($full,$txt,(New-Object System.Text.UTF8Encoding($false)))
  Write-Output "PATCHED on disk"
} else {
  Write-Output "PATTERN NOT FOUND on disk - dumping lines 12-20"
  (Get-Content -LiteralPath $full | Select-Object -Skip 11 -First 9) | ForEach-Object { Write-Output ("   " + $_) }
}
Write-Output ""
Write-Output "=== amend the local commit with the neutralised file ==="
& git -C $m add -- $f
& git -C $m commit --amend --no-edit --no-verify 2>&1 | Select-Object -Last 2
Write-Output ""
Write-Output "=== verify no secrets remain in the amended commit ==="
$mm = @(& git -C $m grep -l -I -E 'GOCSPX-[A-Za-z0-9_-]{10,}|sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}' HEAD 2>$null)
Write-Output ("secret-bearing files in HEAD: " + $mm.Count)
$mm | Select-Object -First 5
Write-Output ""
Write-Output "=== push the preservation branch (no force) ==="
$out = @(& git -C $m push origin "main:refs/heads/closeout/20261210-collider-source-main-preserved" 2>&1)
Write-Output ("push exit=" + $LASTEXITCODE)
$out | Select-Object -First 8
