$ErrorActionPreference='Stop'
$m='C:\Users\D\Documents\collider_flutter_ARGON_6420'
$paths=@('tools/collider_config.py','web/configurator.html','third_party/memex/lib/data/services/gemini_auth_service.dart','tools/cloudflare_worker.js','web/_worker.js','dev/online_test/data/collider_config.json','dev/online_test/data_agents/collider_config.json','dev/online_test/data_cfg/collider_config.json','dev/online_test/data_real/collider_config.json')
$redact='sk-[A-Za-z0-9]{20,}|gsk_[A-Za-z0-9]{20,}|GOCSPX-[A-Za-z0-9_-]{10,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|ghp_[A-Za-z0-9]{30,}|[0-9]{10,}-[a-z0-9]+\.apps\.googleusercontent\.com'
$tmpf = Join-Path $env:TEMP ('mavis-msg-' + [guid]::NewGuid().ToString('N') + '.txt')
$idx = Join-Path $env:TEMP ('mavis-idx-' + [guid]::NewGuid().ToString('N'))
function Build-Redacted([string]$commit,[string]$path){
  $bytes = & git -C $m cat-file blob ("${commit}:" + $path) 2>$null
  if(-not $bytes){ return $null }
  $text = [string]::Join([string][char]10, $bytes)
  $clean = [regex]::Replace($text, $redact, 'REDACTED_SECRET')
  $tmpOut = Join-Path $env:TEMP ('mavis-blob-' + [guid]::NewGuid().ToString('N') + '.txt')
  [IO.File]::WriteAllText($tmpOut, $clean, (New-Object System.Text.UTF8Encoding($false)))
  $blob = (& git -C $m hash-object -w -- $tmpOut | Select-Object -First 1).Trim()
  Remove-Item $tmpOut -Force
  return $blob
}
$base='8a227e76256e5e4e2f6e9b5f249d2240e3e712a6'
$tip=(& git -C $m rev-parse feature/mavis-memex-dropin).Trim()
$commits = @(& git -C $m rev-list --reverse --topo-order ($base + '..' + $tip))
$map=@{}
foreach($c in $commits){
  $tree = (& git -C $m rev-parse ($c + '^{tree}') | Select-Object -First 1).Trim()
  $env:GIT_INDEX_FILE = $idx
  if(Test-Path $idx){ Remove-Item $idx -Force }
  & git -C $m read-tree $tree | Out-Null
  $changed=$false
  foreach($p in $paths){
    $entry = (& git -C $m ls-tree $c -- $p | Select-Object -First 1)
    if($entry){
      $mode = ($entry -split '\s+')[0]
      $nb = Build-Redacted $c $p
      if($nb){ & git -C $m update-index --add --cacheinfo ($mode + ',' + $nb + ',' + $p) | Out-Null; $changed=$true }
    }
  }
  if($changed){ $tree = (& git -C $m write-tree | Select-Object -First 1).Trim() }
  Remove-Item Env:\GIT_INDEX_FILE -ErrorAction SilentlyContinue
  $raw = & git -C $m cat-file commit $c
  $an=''; $ae=''; $ad=''; $cn=''; $ce=''; $cd=''
  $msgArr = New-Object System.Collections.Generic.List[string]
  $inMsg=$false
  foreach($line in $raw){
    if($inMsg){ $msgArr.Add([string]$line); continue }
    if($line -match '^author (.*) <(.*)> (.*)$'){ $an=$Matches[1]; $ae=$Matches[2]; $ad=$Matches[3] }
    elseif($line -match '^committer (.*) <(.*)> (.*)$'){ $cn=$Matches[1]; $ce=$Matches[2]; $cd=$Matches[3] }
    elseif($line -eq ''){ $inMsg=$true }
  }
  [IO.File]::WriteAllText($tmpf, (($msgArr -join [string][char]10) + [string][char]10))
  $oldParents = @((& git -C $m log -1 --pretty=format:%P $c) -split ' ' | Where-Object { $_ })
  $newParents=@()
  foreach($pp in $oldParents){ if($map.ContainsKey($pp)){ $newParents += $map[$pp] } else { $newParents += $pp } }
  $env:GIT_AUTHOR_NAME=$an; $env:GIT_AUTHOR_EMAIL=$ae; $env:GIT_AUTHOR_DATE=$ad
  $env:GIT_COMMITTER_NAME=$cn; $env:GIT_COMMITTER_EMAIL=$ce; $env:GIT_COMMITTER_DATE=$cd
  $al=@('commit-tree',$tree)
  foreach($pp in $newParents){ $al += @('-p',$pp) }
  $al += @('-F',$tmpf)
  $newSha=(& git -C $m @al | Select-Object -First 1).Trim()
  Remove-Item Env:\GIT_AUTHOR_NAME,Env:\GIT_AUTHOR_EMAIL,Env:\GIT_AUTHOR_DATE,Env:\GIT_COMMITTER_NAME,Env:\GIT_COMMITTER_EMAIL,Env:\GIT_COMMITTER_DATE -ErrorAction SilentlyContinue
  $map[$c]=$newSha
}
if(Test-Path $idx){ Remove-Item $idx -Force }
if(Test-Path $tmpf){ Remove-Item $tmpf -Force }
$newTip=$map[$tip]
$pats2='sk-[A-Za-z0-9]{20,}|gsk_[A-Za-z0-9]{20,}|GOCSPX-[A-Za-z0-9_-]{10,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|[0-9]{10,}-[a-z0-9]+\.apps\.googleusercontent\.com'
$bad=@(git -C $m grep -l -I -E $pats2 $newTip 2>$null)
Write-Output ('new tip ' + $newTip.Substring(0,8) + ' secretFiles=' + $bad.Count)
$bad | ForEach-Object { Write-Output ('   ' + $_) }
$newTip | Set-Content 'C:\Users\D\mavis-outlier\tools\mavis-6420-newtip.txt' -Encoding ascii