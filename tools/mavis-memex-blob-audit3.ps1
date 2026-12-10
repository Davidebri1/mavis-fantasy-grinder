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
    [void]$seen[$blob].Add($repo)
  }
}
foreach ($k in $seen.Keys) {
  $repo = $seen[$k][0]
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName='git'; $psi.Arguments='-C "'+$repo+'" cat-file blob '+$k
  $psi.UseShellExecute=$false; $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true
  $p=[System.Diagnostics.Process]::Start($psi)
  $ms = New-Object System.IO.MemoryStream
  $p.StandardOutput.BaseStream.CopyTo($ms)
  $p.WaitForExit()
  $bytes = $ms.ToArray()
  $txt = [System.Text.Encoding]::UTF8.GetString($bytes)
  $kind = 'source'
  if ($txt -match '^\d+(\r?\n\d+){3,}') { $kind = 'BYTE-DUMP' }
  elseif ($txt -match 'REDACTED_SECRET') { $kind = 'placeholder-REDACTED_SECRET' }
  elseif ($txt -match 'clientId') { $kind = 'source-with-client-id' }
  $hasSecret = if ($txt -match 'GOCSPX-|gsk_[A-Za-z0-9]{20,}') { 'HAS-SECRET' } else { 'no-secret' }
  $repos = ($seen[$k] | Sort-Object -Unique)
  Write-Output ($k.Substring(0,10) + '  ' + $kind + '  ' + $hasSecret + '  branches=' + $seen[$k].Count + '  repos=' + $repos.Count)
  $seen[$k] | Sort-Object -Unique | ForEach-Object { Write-Output ('      ' + (Split-Path $_ -Leaf)) }
}
