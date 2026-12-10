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
    if (-not $blob -or $blob -like '*:*') { continue }
    if (-not $seen.ContainsKey($blob)) { $seen[$blob] = New-Object System.Collections.ArrayList }
    [void]$seen[$blob].Add($repo + ' :: ' + $b)
  }
}
Write-Output ('distinct blobs: ' + $seen.Count)
foreach ($k in $seen.Keys) {
  $repo = ($seen[$k][0] -split ' :: ')[0]
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName='git'; $psi.Arguments='-C "'+$repo+'" cat-file blob '+$k
  $psi.UseShellExecute=$false; $psi.RedirectStandardOutput=$true
  $p=[System.Diagnostics.Process]::Start($psi)
  $buf = New-Object byte[] 160
  $n = $p.StandardOutput.BaseStream.Read($buf,0,160)
  $txt = [System.Text.Encoding]::UTF8.GetString($buf,0,$n)
  $kind = 'source'
  if ($txt -match '^\d+(\r?\n\d+){3,}') { $kind = 'BYTE-DUMP' }
  elseif ($txt -match 'REDACTED_SECRET') { $kind = 'placeholder-REDACTED_SECRET' }
  elseif ($txt -match 'clientId') { $kind = 'source-with-client-id' }
  Write-Output ($k.Substring(0,10) + '  ' + $kind + '  used-by=' + $seen[$k].Count + ' branches in ' + (($seen[$k] | ForEach-Object { ($_ -split ' :: ')[0] } | Sort-Object -Unique) -join ', '))
  $p.Kill()
}
