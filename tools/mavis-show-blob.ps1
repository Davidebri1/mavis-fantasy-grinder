$ErrorActionPreference='Stop'
function Show-Blob($repo,$spec,$label) {
  Write-Output ("===== " + $label + " (" + $spec + ") =====")
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = 'git'
  $psi.Arguments = '-C "' + $repo + '" cat-file blob ' + $spec
  $psi.UseShellExecute = $false
  $psi.RedirectStandardOutput = $true
  $p = [System.Diagnostics.Process]::Start($psi)
  $sr = New-Object System.IO.StreamReader($p.StandardOutput.BaseStream, [System.Text.Encoding]::UTF8)
  $text = $sr.ReadToEnd()
  $p.WaitForExit()
  $lines = $text -split "`r?`n"
  Write-Output ("lines=" + $lines.Count + " chars=" + $text.Length)
  $lines | Select-Object -First 12 | ForEach-Object { Write-Output ("  |" + $_) }
}
Show-Blob 'C:\Users\D\Documents\collider-source-Mimo' '82de620' 'mimo-82de620 (HEAD e90fa14)'
Show-Blob 'C:\Users\D\Documents\collider-source-Mimo' 'a779ee7' 'mimo-a779ee7 (index/upstream)'
Show-Blob 'C:\Users\D\Documents\collider-source-Mimo' '3216630:third_party/memex/lib/data/services/gemini_auth_service.dart' 'mimo-3216630 published original'
