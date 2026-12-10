$ErrorActionPreference='SilentlyContinue'
$mimo='C:\Users\D\Documents\collider-source-Mimo'
$path='third_party/memex/lib/data/services/gemini_auth_service.dart'
Write-Output '--- grep -I on the garbage path (origin/main) ---'
git -C $mimo grep -I -l -E '^[0-9]{2,}$' origin/main -- $path
Write-Output ("exit=" + $LASTEXITCODE)
Write-Output '--- grep without -I ---'
git -C $mimo grep -l -E '^[0-9]{2,}$' origin/main -- $path
Write-Output ("exit=" + $LASTEXITCODE)
Write-Output '--- first 200 chars of blob in origin/main ---'
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName='git'; $psi.Arguments='-C "'+$mimo+'" cat-file blob 82de620bda385a89a19d9795feb6421a6bbeb0af'
$psi.UseShellExecute=$false; $psi.RedirectStandardOutput=$true
$p=[System.Diagnostics.Process]::Start($psi); $sr=New-Object System.IO.StreamReader($p.StandardOutput.BaseStream,[System.Text.Encoding]::UTF8)
$t=$sr.ReadToEnd(); $p.WaitForExit()
Write-Output ($t.Substring(0,200))
Write-Output '--- does the app import third_party/memex? ---'
git -C $mimo grep -l -I 'third_party/memex' origin/main -- lib 2>$null
Write-Output ("exit=" + $LASTEXITCODE)
