$ErrorActionPreference='Stop'
$d='C:\Users\D\DFS Github'
$wf='.github/workflows/ci.yml'
$branches=@('fantasy-grinder-current','fantasy-grinder-root')
$map=@{}
foreach($b in $branches){
  $old=(& git -C $d rev-parse $b).Trim()
  $parents=@((& git -C $d log -1 --pretty=format:%P $b) -split ' ' | Where-Object { $_ })
  $commits=@(& git -C $d rev-list --reverse --topo-order $old)
  $m2=@{}
  $idx = Join-Path $env:TEMP ('mavis-idx-' + [guid]::NewGuid().ToString('N'))
  $tmpf = Join-Path $env:TEMP ('mavis-msg-' + [guid]::NewGuid().ToString('N') + '.txt')
  foreach($c in $commits){
    $tree=(& git -C $d rev-parse ($c + '^{tree}') | Select-Object -First 1).Trim()
    $hasWf = @(git -C $d ls-tree $c -- $wf | Select-Object -First 1)
    if($hasWf){
      $env:GIT_INDEX_FILE=$idx
      if(Test-Path $idx){ Remove-Item $idx -Force }
      & git -C $d read-tree $tree | Out-Null
      & git -C $d update-index --force-remove -- $wf | Out-Null
      $tree=(& git -C $d write-tree | Select-Object -First 1).Trim()
      Remove-Item Env:\GIT_INDEX_FILE -ErrorAction SilentlyContinue
    }
    $raw=& git -C $d cat-file commit $c
    $an='';$ae='';$ad='';$cn='';$ce='';$cd=''
    $msgArr=New-Object System.Collections.Generic.List[string]
    $inMsg=$false
    foreach($line in $raw){
      if($inMsg){ $msgArr.Add([string]$line); continue }
      if($line -match '^author (.*) <(.*)> (.*)$'){ $an=$Matches[1];$ae=$Matches[2];$ad=$Matches[3] }
      elseif($line -match '^committer (.*) <(.*)> (.*)$'){ $cn=$Matches[1];$ce=$Matches[2];$cd=$Matches[3] }
      elseif($line -eq ''){ $inMsg=$true }
    }
    [IO.File]::WriteAllText($tmpf,(($msgArr -join [string][char]10)+[string][char]10))
    $np=@(); foreach($pp in $parents){ }
    $op=@((& git -C $d log -1 --pretty=format:%P $c) -split ' ' | Where-Object { $_ })
    $newP=@(); foreach($pp in $op){ if($m2.ContainsKey($pp)){ $newP += $m2[$pp] } else { $newP += $pp } }
    $env:GIT_AUTHOR_NAME=$an;$env:GIT_AUTHOR_EMAIL=$ae;$env:GIT_AUTHOR_DATE=$ad
    $env:GIT_COMMITTER_NAME=$cn;$env:GIT_COMMITTER_EMAIL=$ce;$env:GIT_COMMITTER_DATE=$cd
    $al=@('commit-tree',$tree); foreach($pp in $newP){ $al += @('-p',$pp) }; $al += @('-F',$tmpf)
    $newSha=(& git -C $d @al | Select-Object -First 1).Trim()
    Remove-Item Env:\GIT_AUTHOR_NAME,Env:\GIT_AUTHOR_EMAIL,Env:\GIT_AUTHOR_DATE,Env:\GIT_COMMITTER_NAME,Env:\GIT_COMMITTER_EMAIL,Env:\GIT_COMMITTER_DATE -ErrorAction SilentlyContinue
    $m2[$c]=$newSha
  }
  if(Test-Path $idx){ Remove-Item $idx -Force }
  if(Test-Path $tmpf){ Remove-Item $tmpf -Force }
  $newTip=$m2[$old]
  $map[$b]=$newTip
  Write-Output ("{0}: {1} -> {2} ({3} commits)" -f $b,$old.Substring(0,8),$newTip.Substring(0,8),$commits.Count)
}
$map | ConvertTo-Json | Set-Content 'C:\Users\D\mavis-outlier\tools\mavis-dfs-map.json' -Encoding UTF8
Write-Output 'DFS MAP WRITTEN'