$ErrorActionPreference='SilentlyContinue'
$a='C:\Users\D\Documents\collider_flutter_ARGON_6420'
Write-Output '--- files with gsk_/groq in 8ff9488 ---'
git -C $a grep -l -I -E 'gsk_[A-Za-z0-9]{20,}' 8ff9488 2>$null
Write-Output '--- files with sk- pattern ---'
git -C $a grep -l -I -E 'sk-[A-Za-z0-9]{32,}' 8ff9488 2>$null
Write-Output '--- 8ff9488 commit summary ---'
git -C $a show --stat --oneline 8ff9488 2>$null | Select-Object -First 25
Write-Output '--- which commit introduced gsk_ ---'
git -C $a log --oneline -S'gsk_' 8ff9488 2>$null | Select-Object -First 5
