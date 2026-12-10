$ErrorActionPreference='Stop'
$m='C:\Users\D\mavis-outlier'
$paths=@('tools/mavis-fix-memex-secret.ps1','tools/mavis-rebuild-chain.ps1')
$blobs=@{}
foreach($p in $paths){
  $blobs[$p] = (& git -C $m hash-object -w -- $p | Select-Object -First 1).Trim()
}

$chain = @(
  @{old='bf78f4b12a216c66a7bf0e192c288a813f2bbf90'; ps=@('fbe011bc7fd38bbd531af96e2977dfca839ee463')},
  @{old='2dbcb622248ebae78a697e18f6af860da4276f23'; ps=@('bf78f4b12a216c66a7bf0e192c288a813f2bbf90')},
  @{old='ed5abafefb28c84c449e1df8ed92a9f5ca8e25cb'; ps=@('2dbcb622248ebae78a697e18f6af860da4276f23')},
  @{old='b651b01f8da552cbb9f0cc491826f590c49af901'; ps=@('ed5abafefb28c84c449e1df8ed92a9f5ca8e25cb','43347796852806a813a9890c6b4ab0e39510f07d')},
  @{old='76df4aadfcff3890a52d9be41af08209a60e5e35'; ps=@('b651b01f8da552cbb9f0cc491826f590c49af901')},
  @{old='a95486878f6167d8a76518bdb570b4bd4c109b3a'; ps=@('76df4aadfcff3890a52d9be41af08209a60e5e35')},
  @{old='9babbd13f491b9616f8702cf7e6a6ce32f3c4660'; ps=@('2ec37fdf447db0b2baec0d17c99a7ec5eccc03ac')},
  @{old='eaee41ca318ad1e249282a0a29e46ba821c4870d'; ps=@('9babbd13f491b9616f8702cf7e6a6ce32f3c4660')},
  @{old='3439226bd9a2201a06d14fa0f0e52be99cc59bbd'; ps=@('6ea601126b0e4e27bc6b56b3c17c1a3aa388831d','eaee41ca318ad1e249282a0a29e46ba821c4870d')},
  @{old='1478288449b56fdeb18b182fc38919f99de0a4af'; ps=@('3439226bd9a2201a06d14fa0f0e52be99cc59bbd','2dbcb622248ebae78a697e18f6af860da4276f23')}
)

$map=@{}
$tmp = Join-Path $env:TEMP ('mavis-msg-' + [guid]::NewGuid().ToString('N') + '.txt')
$idx = Join-Path $env:TEMP ('mavis-idx-' + [guid]::NewGuid().ToString('N'))
$NL = [string][char]10
foreach($c in $chain){
  $tree = (& git -C $m rev-parse ($c.old + '^{tree}') | Select-Object -First 1).Trim()
  $env:GIT_INDEX_FILE = $idx
  if(Test-Path $idx){ Remove-Item $idx -Force }
  & git -C $m read-tree $tree | Out-Null
  $changed=$false
  foreach($p in $paths){
    $entry = (& git -C $m ls-tree $c.old -- $p | Select-Object -First 1)
    if($entry){
      $mode = ($entry -split '\s+')[0]
      & git -C $m update-index --add --cacheinfo ($mode + ',' + $blobs[$p] + ',' + $p) | Out-Null
      $changed=$true
    }
  }
  if($changed){ $tree = (& git -C $m write-tree | Select-Object -First 1).Trim() }
  Remove-Item Env:\GIT_INDEX_FILE -ErrorAction SilentlyContinue

  $raw = & git -C $m cat-file commit $c.old
  $an=''; $ae=''; $ad=''; $cn=''; $ce=''; $cd=''
  $msgArr = New-Object System.Collections.Generic.List[string]
  $inMsg=$false
  foreach($line in $raw){
    if($inMsg){ $msgArr.Add([string]$line); continue }
    if($line -match '^author (.*) <(.*)> (.*)$'){ $an=$Matches[1]; $ae=$Matches[2]; $ad=$Matches[3] }
    elseif($line -match '^committer (.*) <(.*)> (.*)$'){ $cn=$Matches[1]; $ce=$Matches[2]; $cd=$Matches[3] }
    elseif($line -eq ''){ $inMsg=$true }
  }
  $msgText = ($msgArr -join $NL)
  [IO.File]::WriteAllText($tmp, $msgText + $NL)

  $newParents=@()
  foreach($p in $c.ps){ if($map.ContainsKey($p)){ $newParents += $map[$p] } else { $newParents += $p } }
  $env:GIT_AUTHOR_NAME=$an; $env:GIT_AUTHOR_EMAIL=$ae; $env:GIT_AUTHOR_DATE=$ad
  $env:GIT_COMMITTER_NAME=$cn; $env:GIT_COMMITTER_EMAIL=$ce; $env:GIT_COMMITTER_DATE=$cd
  $argList=@('commit-tree',$tree)
  foreach($p in $newParents){ $argList += @('-p',$p) }
  $argList += @('-F',$tmp)
  $newSha=(& git -C $m @argList | Select-Object -First 1).Trim()
  Remove-Item Env:\GIT_AUTHOR_NAME,Env:\GIT_AUTHOR_EMAIL,Env:\GIT_AUTHOR_DATE,Env:\GIT_COMMITTER_NAME,Env:\GIT_COMMITTER_EMAIL,Env:\GIT_COMMITTER_DATE -ErrorAction SilentlyContinue
  $map[$c.old]=$newSha
  Write-Output ("{0} -> {1}  msg='{2}'" -f $c.old.Substring(0,8), $newSha.Substring(0,8), $msgText.Substring(0,[Math]::Min(60,$msgText.Length)))
}
if(Test-Path $idx){ Remove-Item $idx -Force }
if(Test-Path $tmp){ Remove-Item $tmp -Force }
$map | ConvertTo-Json | Set-Content "$m\tools\mavis-chain3-map.json" -Encoding UTF8
Write-Output 'MAP3 WRITTEN'