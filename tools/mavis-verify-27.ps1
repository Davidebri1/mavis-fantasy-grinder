$ErrorActionPreference='Continue'
$root='C:\Users\D\mavis-outlier'
$a = Get-Content "$root\tools\mavis-audit-state.json" -Raw | ConvertFrom-Json
$cands = $a | Where-Object { $_.state -eq 'no-upstream' }
foreach($c in $cands){
  $repo=$c.repo; $bn=$c.branch
  $remotes = @(& git -C $repo remote 2>$null)
  $hit=@()
  foreach($rem in $remotes){
    $lines = @(& git -C $repo ls-remote $rem 2>$null)
    foreach($l in $lines){
      if($l -match ('refs/heads/' + [regex]::Escape($bn) + '$')){ $hit += ($rem + ' ' + $l) }
    }
  }
  $loc = (& git -C $repo rev-parse $bn 2>$null | Select-Object -First 1)
  Write-Output ("REPO={0}`nBRANCH={1}`nLOCAL={2}`nREMOTEHIT={3}`n---" -f $repo,$bn,$loc,($hit -join ' | '))
}