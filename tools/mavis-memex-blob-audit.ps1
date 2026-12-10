$ErrorActionPreference='SilentlyContinue'
$scope = Get-Content -Raw 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' | ConvertFrom-Json
$path = 'third_party/memex/lib/data/services/gemini_auth_service.dart'
$seen = @{}
foreach ($s in $scope) {
  $repo = $s.path
  if (-not (Test-Path $repo)) { continue }
  $branches = git -C $repo for-each-ref --format='%(refname:short)' refs/heads 2>$null
  foreach ($b in $branches) {
    if (-not $b) { continue }
    $blob = (git -C $repo rev-parse ($b + ':' + $path) 2>$null | Out-String).Trim()
    if (-not $blob -or $blob -eq ($b + ':' + $path)) { continue }
    if (-not $seen.ContainsKey($blob)) { $seen[$blob] = New-Object System.Collections.ArrayList }
    [void]$seen[$blob].Add($repo + ' :: ' + $b)
  }
}
Write-Output ('distinct blobs for the memex auth file across all scope branches: ' + $seen.Count)
foreach ($k in $seen.Keys) {
  $repo = ($seen[$k][0] -split ' :: ')[0]
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName='git'; $psi.Arguments='-C "'+$repo+'" cat-file blob '+$k
  $psi.UseShellExecute=$false; $psi.RedirectStandardOutput=$true
  $p=[System.Diagnostics.Process]::Start($psi); $sr=New-Object System.IO.StreamReader($p.StandardOutput.BaseStream,[System.Text.Encoding]::UTF8)
  $head = New-Object char[] 120; $read = $sr.Read($head,0,120); $p.WaitForExit()
  $txt = (-join $head[0..($read-1)])
  $kind = 'source'
  if ($txt -match '^\d+(\r?\n\d+){3,}') { $kind = 'BYTE-DUMP' }
  elseif ($txt -match 'REDACTED_SECRET') { $kind = 'placeholder-REDACTED_SECRET' }
  elseif ($txt -match 'clientId') { $kind = 'source-with-client-id' }
  Write-Output ($k.Substring(0,10) + '  ' + $kind + '  uses=' + $seen[$k].Count + '  e.g. ' + $seen[$k][0])
}
