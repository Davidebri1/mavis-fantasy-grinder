$ErrorActionPreference='Continue'
$ProgressPreference='SilentlyContinue'
$LOG='C:\Users\D\mavis-outlier\tools\mavis-final-push.jsonl'
if(Test-Path $LOG){ Remove-Item $LOG -Force }
function W($o){ Add-Content -Path $LOG -Value ($o | ConvertTo-Json -Compress -Depth 6) -Encoding utf8 }
$repos = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Raw | ConvertFrom-Json
foreach($r in $repos){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  if($common -ne $gd){ continue }
  $rec=[ordered]@{ repo=$p; pushed=@(); skipped=@(); notes=@() }
  $remotes=@(& git -C $p remote 2>$null)
  foreach($rn in $remotes){ & git -C $p fetch $rn 2>&1 | Out-Null }
  $def=$null; $defRemote=$null
  foreach($rn in $remotes){
    $raw = & git -C $p ls-remote --symref $rn HEAD 2>$null | Select-String 'ref:' | Select-Object -First 1
    if($raw){ $t=$raw.ToString(); if($t -match 'refs/heads/([^\s]+)'){ $def=$Matches[1]; $defRemote=$rn; break } }
  }
  $brs=@(& git -C $p for-each-ref --format='%(refname:short)|%(upstream:short)|%(upstream:remotename)' refs/heads 2>$null)
  foreach($b in $brs){
    if(-not $b){continue}
    $x=$b -split '\|'; $bn=$x[0]; $up=$x[1]; $upr=$x[2]
    $target=$null
    if($up){ $target=$upr } else {
      $sha=(& git -C $p rev-parse $bn 2>$null); if(-not $sha){continue}
      $defSha=(& git -C $p rev-parse $def 2>$null)
      $contained=$false
      if($defSha){ & git -C $p merge-base --is-ancestor $sha $defSha 2>$null; if($LASTEXITCODE -eq 0){$contained=$true} }
      if(-not $contained -and $defRemote){ $target=$defRemote }
    }
    if(-not $target){ continue }
    $remoteRef = ('refs/remotes/' + $target + '/' + $bn)
    $localSha=(& git -C $p rev-parse $bn 2>$null)
    $remoteSha=(& git -C $p rev-parse $remoteRef 2>$null)
    if($localSha -and $remoteSha){
      & git -C $p merge-base --is-ancestor $localSha $remoteSha 2>$null
      if($LASTEXITCODE -eq 0){ $rec.skipped += [ordered]@{ branch=$bn; why='already on remote' }; continue }
      & git -C $p merge-base --is-ancestor $remoteSha $localSha 2>$null
      if($LASTEXITCODE -ne 0){ $rec.skipped += [ordered]@{ branch=$bn; why='diverged from remote (not force-pushed)' }; continue }
    }
    $out=@(& git -C $p push $target ($bn + ':refs/heads/' + $bn) 2>&1)
    if($LASTEXITCODE -eq 0){ $rec.pushed += [ordered]@{ branch=$bn; remote=$target } }
    else { $rec.skipped += [ordered]@{ branch=$bn; why=(($out | Select-Object -Last 2) -join ' ') } }
  }
  W $rec
}
Write-Output 'FINAL PUSH DONE'