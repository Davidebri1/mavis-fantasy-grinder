$ErrorActionPreference='SilentlyContinue'
$a='C:\Users\D\Documents\collider_flutter_ARGON_6420'
$blob='a779ee77dab35bb80eb6e2413727d12420def01e'
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName='git'; $psi.Arguments='-C "'+$a+'" cat-file blob '+$blob
$psi.UseShellExecute=$false; $psi.RedirectStandardOutput=$true
$p=[System.Diagnostics.Process]::Start($psi); $sr=New-Object System.IO.StreamReader($p.StandardOutput.BaseStream,[System.Text.Encoding]::UTF8)
$t=$sr.ReadToEnd(); $p.WaitForExit()
$lines = $t -split "`r?`n"
Write-Output ('total lines: ' + $lines.Count)
$i=0
foreach ($l in $lines) {
  if ($l -match 'gsk_|sk-|AKIA|GOCSPX|api[_-]?key|API_KEY|token|secret|client_?[Ii]d|681255809395|googleusercontent') {
    Write-Output ("[" + $i + "] " + $l)
  }
  $i++
}
