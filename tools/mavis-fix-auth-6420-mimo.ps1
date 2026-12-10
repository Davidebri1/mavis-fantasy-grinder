$ErrorActionPreference='Continue'
$nl = [string][char]10
function Git($repo,$argsList) {
  $out = & git -C $repo @argsList 2>&1
  return ($out | Out-String).Trim()
}
$good = 'a779ee77dab35bb80eb6e2413727d12420def01e'
$path = 'third_party/memex/lib/data/services/gemini_auth_service.dart'

# ---------- ARGON 6420 ----------
$a = 'C:\Users\D\Documents\collider_flutter_ARGON_6420'
Write-Output '===== ARGON_6420 feature/mavis-memex-dropin ====='
Write-Output ('ahead/behind vs origin: ' + (Git $a @('rev-list','--left-right','--count','origin/feature/mavis-memex-dropin...feature/mavis-memex-dropin')))
Write-Output ('HEAD blob: ' + (Git $a @('rev-parse',"HEAD:$path")))
Git $a @('add','--','third_party/memex/lib/data/services/gemini_auth_service.dart') | Out-Null
$msg = 'closeout 2026-12-10: restore Gemini OAuth service source in third_party/memex' + $nl + $nl + 'The working tree carried the real upstream service file. The committed copy' + $nl + 'held a literal REDACTED_SECRET placeholder for the OAuth client id, which breaks' + $nl + 'Google sign-in. The client secret stays out of the repo and is supplied at build' + $nl + 'time with --dart-define=GEMINI_OAUTH_CLIENT_SECRET.'
$msgFile = 'C:\Users\D\mavis-outlier\tools\_msg_argon6420.txt'
Set-Content -Path $msgFile -Value $msg -Encoding UTF8
Write-Output (Git $a @('commit','-F',$msgFile))
Write-Output ('new HEAD blob: ' + (Git $a @('rev-parse',"HEAD:$path")))
Write-Output (Git $a @('push','origin','feature/mavis-memex-dropin'))

# ---------- Mimo ----------
$m = 'C:\Users\D\Documents\collider-source-Mimo'
Write-Output '===== Mimo feature/mavis-memex-dropin ====='
Write-Output ('ahead/behind vs origin: ' + (Git $m @('rev-list','--left-right','--count','origin/feature/mavis-memex-dropin...feature/mavis-memex-dropin')))
Write-Output ('HEAD blob: ' + (Git $m @('rev-parse',"HEAD:$path")))
Write-Output ('index blob: ' + (Git $m @('rev-parse',":$path")))
$msg2 = 'closeout 2026-12-10: restore Gemini OAuth service source in third_party/memex' + $nl + $nl + 'The committed copy of this file had been written as a decimal byte dump' + $nl + '(one line per byte value), so the Dart source was unreadable. This restores the real' + $nl + 'service file. The OAuth client secret is not carried in the repo; supply it at build' + $nl + 'time with --dart-define=GEMINI_OAUTH_CLIENT_SECRET.'
$msgFile2 = 'C:\Users\D\mavis-outlier\tools\_msg_mimo.txt'
Set-Content -Path $msgFile2 -Value $msg2 -Encoding UTF8
Write-Output (Git $m @('commit','-F',$msgFile2))
Write-Output ('new HEAD blob: ' + (Git $m @('rev-parse',"HEAD:$path")))
Write-Output (Git $m @('push','origin','feature/mavis-memex-dropin'))
Write-Output (Git $m @('push','origin','feature/mavis-memex-dropin:refs/heads/closeout/20261210-memex-dropin-mimo'))
