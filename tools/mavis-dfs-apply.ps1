$ErrorActionPreference='Stop'
$d='C:\Users\D\DFS Github'
$map=Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-dfs-map.json' -Raw | ConvertFrom-Json
foreach($b in @('fantasy-grinder-current','fantasy-grinder-root')){
  $new=$map.$b
  $cur=(& git -C $d rev-parse $b).Trim()
  & git -C $d branch ("closeout/20261210-pre-workflow-scope-" + ($b -replace '[^A-Za-z0-9]','-')) $cur
  $out=@(git -C $d push origin ("${new}:refs/heads/$b") 2>&1)
  Write-Output ("[{0}] {1}" -f $(if($LASTEXITCODE -eq 0){'OK '}else{'ERR'}), $b)
  if($LASTEXITCODE -ne 0){ $out | Select-Object -Last 6 | ForEach-Object { Write-Output ('   ' + $_.ToString().Trim()) } } else {
    & git -C $d update-ref ("refs/heads/" + $b) $new $cur
    Write-Output ('   local ref updated to ' + $new.Substring(0,8))
  }
}
Write-Output '--- verify remote ---'
git -C $d ls-remote origin 2>&1 | Select-String 'fantasy-grinder-current|fantasy-grinder-root'