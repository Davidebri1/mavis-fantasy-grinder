
$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
Write-Output "=== are Mimo local-main commits preserved on any remote branch? ==="
foreach($sha in @('df0cf2b','e6dc6da','85a8f0c','9b05972')){
  $r = @(& git -C $m branch -r --contains $sha 2>$null)
  Write-Output ("  " + $sha + " -> " + $(if($r.Count){$r -join ' '}else{'NOT ON ANY REMOTE'}))
}
Write-Output ""
Write-Output "=== DIVERGED repos: are their local-main unique commits on any remote? ==="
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
  if(-not $localSha -or -not $remoteSha){ continue }
  & git -C $p merge-base --is-ancestor $remoteSha $localSha 2>$null
  if($LASTEXITCODE -eq 0){ continue }
  & git -C $p merge-base --is-ancestor $localSha $remoteSha 2>$null
  if($LASTEXITCODE -eq 0){ continue }
  # DIVERGED
  $uniq = @(& git -C $p log --oneline "$defRemote/$def..$def" 2>$null)
  $onRemote = $false
  foreach($u in $uniq){ $sha = ($u -split ' ')[0]; $rr=@(& git -C $p branch -r --contains $sha 2>$null); if($rr.Count -gt 0){ $onRemote=$true; break } }
  Write-Output ("  DIVERGED " + (Split-Path $p -Leaf).PadRight(46) + " uniqueLocal=" + $uniq.Count + " preservedOnRemote=" + $onRemote + "  remote=" + (& git -C $p remote get-url $defRemote 2>$null))
}
