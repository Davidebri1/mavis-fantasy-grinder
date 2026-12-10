$ErrorActionPreference='Continue'
$root='C:\Users\D\mavis-outlier'
$scope = Get-Content "$root\tools\mavis-scope.json" -Raw | ConvertFrom-Json
$res = New-Object System.Collections.ArrayList
foreach($r in $scope){
  $repo=$r.path
  if(-not (Test-Path -LiteralPath $repo)){ continue }
  $lines = @(git -C $repo status --porcelain 2>$null)
  if($lines.Count -gt 0){
    $tracked = @($lines | Where-Object { $_ -notmatch '^\?\?' })
    $untracked = @($lines | Where-Object { $_ -match '^\?\?' })
    [void]$res.Add([pscustomobject]@{repo=$repo; tracked=$tracked.Count; untracked=$untracked.Count; sample=(($tracked | Select-Object -First 3) -join ' ; ')})
  }
}
Write-Output ('repos with dirty state: ' + $res.Count)
$res | ForEach-Object { Write-Output ("{0} :: tracked={1} untracked={2} :: {3}" -f $_.repo, $_.tracked, $_.untracked, $_.sample) }