$ErrorActionPreference='SilentlyContinue'
$m='C:\Users\D\Documents\collider-source-Mimo'
$path='third_party/memex/lib/data/services/gemini_auth_service.dart'
Write-Output '--- local branches still carrying the byte-dump blob ---'
git -C $m for-each-ref --format='%(refname:short) %(objectname)' refs/heads | ForEach-Object {
  $parts = $_ -split ' '
  $b = $parts[0]
  $blob = (git -C $m rev-parse ($b + ':' + $path) 2>$null | Out-String).Trim()
  if ($blob -eq '82de620bda385a89a19d9795feb6421a6bbeb0af') { Write-Output ('  ' + $b) }
}
Write-Output '--- remote branches still carrying it (after repair) ---'
git -C $m for-each-ref --format='%(refname:short)' refs/remotes/origin | ForEach-Object {
  $b = $_
  $blob = (git -C $m rev-parse ($b + ':' + $path) 2>$null | Out-String).Trim()
  if ($blob -eq '82de620bda385a89a19d9795feb6421a6bbeb0af') { Write-Output ('  ' + $b) }
}
Write-Output '--- BOM check on the blob ---'
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName='git'; $psi.Arguments='-C "'+$m+'" cat-file blob 82de620bda385a89a19d9795feb6421a6bbeb0af'
$psi.UseShellExecute=$false; $psi.RedirectStandardOutput=$true
$p=[System.Diagnostics.Process]::Start($psi); $ms=New-Object System.IO.MemoryStream
$p.StandardOutput.BaseStream.CopyTo($ms); $p.WaitForExit()
$b = $ms.ToArray()
Write-Output ('first bytes: ' + $b[0] + ' ' + $b[1] + ' ' + $b[2] + ' ' + $b[3])
$txt=[System.Text.Encoding]::UTF8.GetString($b)
Write-Output ('regex without BOM: ' + ($txt -match '^\d+(\r?\n\d+){3,}'))
$txt2 = $txt.TrimStart([char]0xFEFF)
Write-Output ('regex with BOM trimmed: ' + ($txt2 -match '^\d+(\r?\n\d+){3,}'))
