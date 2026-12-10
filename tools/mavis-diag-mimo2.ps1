
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== what is in the 1105-file closeout commit on local main? ==="
& git -C $m show --stat --pretty=format:'%h %s' 85a8f0c 2>$null | Select-Object -First 4
$files = @(& git -C $m show --name-only --pretty=format:'' 85a8f0c 2>$null | Where-Object { $_ })
Write-Output ("total files: " + $files.Count)
$groups = @{}
foreach($f in $files){ $t=($f -split '/')[0]; if(-not $groups.ContainsKey($t)){$groups[$t]=0}; $groups[$t]++ }
$groups.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 12 | ForEach-Object { Write-Output ("   " + $_.Key + " = " + $_.Value) }
Write-Output ""
Write-Output "=== is it a junk sweep? sample paths ==="
$files | Select-Object -First 5
Write-Output "... build/tool junk present? ..."
Write-Output ("  build/ entries:    " + @($files | Where-Object { $_ -like 'build/*' }).Count)
Write-Output ("  .dart_tool entries: " + @($files | Where-Object { $_ -like '.dart_tool/*' }).Count)
Write-Output ("  third_party:       " + @($files | Where-Object { $_ -like 'third_party/*' }).Count)
Write-Output ("  docs/ or assets/:  " + @($files | Where-Object { $_ -like 'docs/*' -or $_ -like 'assets/*' }).Count)
Write-Output ""
Write-Output "=== default branch push state across ALL scope repos ==="
$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json
foreach($r in $repos){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  if($common -ne $gd){ continue }
  $remotes=@(& git -C $p remote 2>$null)
  $def=$null; $defRemote=$null
  foreach($rn in $remotes){
    $raw = & git -C $p ls-remote --symref $rn HEAD 2>$null | Select-String 'ref:' | Select-Object -First 1
    if($raw){ $t=$raw.ToString(); if($t -match 'refs/heads/([^\s]+)'){ $def=$Matches[1]; $defRemote=$rn; break } }
  }
  if(-not $def){ continue }
  $localSha=(& git -C $p rev-parse $def 2>$null)
  $remoteSha=(& git -C $p rev-parse "$defRemote/$def" 2>$null)
  if(-not $localSha -or -not $remoteSha){ Write-Output ("  " + (Split-Path $p -Leaf).PadRight(40) + " def=$def remote=$defRemote  (missing ref)"); continue }
  $state='equal'
  & git -C $p merge-base --is-ancestor $remoteSha $localSha 2>$null
  if($LASTEXITCODE -eq 0){ $state='local-ahead(fast-forwardable)' }
  else {
    & git -C $p merge-base --is-ancestor $localSha $remoteSha 2>$null
    if($LASTEXITCODE -eq 0){ $state='local-BEHIND' }
    else { $state='DIVERGED' }
  }
  Write-Output ("  " + (Split-Path $p -Leaf).PadRight(40) + " def=" + $def.PadRight(12) + " state=" + $state)
}
