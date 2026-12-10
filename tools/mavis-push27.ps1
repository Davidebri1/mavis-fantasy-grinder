$ErrorActionPreference='Continue'
$root='C:\Users\D\mavis-outlier'
$a = Get-Content "$root\tools\mavis-audit-state.json" -Raw | ConvertFrom-Json
$cands = $a | Where-Object { $_.state -eq 'no-upstream' }
$res = New-Object System.Collections.ArrayList
foreach($c in $cands){
  $repo=$c.repo; $bn=$c.branch
  $remotes = @(& git -C $repo remote 2>$null)
  if($remotes.Count -eq 0){ [void]$res.Add([pscustomobject]@{repo=$repo;branch=$bn;ok=$false;detail='no remote configured'}); continue }
  $rem = $remotes[0]
  $out = @(& git -C $repo push $rem "${bn}:refs/heads/${bn}" 2>&1)
  $code = $LASTEXITCODE
  $detail = (($out | ForEach-Object { $_.ToString().Trim() }) -join ' ~ ')
  if($detail.Length -gt 900){ $detail = $detail.Substring(0,900) }
  [void]$res.Add([pscustomobject]@{repo=$repo;branch=$bn;remote=$rem;ok=($code -eq 0);exit=$code;detail=$detail})
}
$res | ConvertTo-Json -Depth 4 | Set-Content "$root\tools\mavis-push27-results.json" -Encoding UTF8
Write-Output ('attempted=' + $res.Count)
foreach($x in $res){ Write-Output ("[{0}] {1} :: {2}" -f $(if($x.ok){'OK '}else{'ERR'}), $x.branch, $x.detail) }