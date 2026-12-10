$ErrorActionPreference='Stop'
$m='C:\Users\D\Documents\collider_flutter_ARGON_8474'
$paths=@('tools/collider_config.py','web/configurator.html','tools/cloudflare_worker.js','web/_worker.js')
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

$chains = @(
  @{branch='session-52917-opus'; tip='f46e64dc8bb7fca941e4869c13913eddfd31a316'; base='c392932fae088f295c3f13a1824fe08a7bb3f770'},
  @{branch='session-37418-rollback-backup'; tip='406fec20bc870ca1cf84393a4123db410ce87382'; base='c392932fae088f295c3f13a1824fe08a7bb3f770'},
  @{branch='feature/ambient-chat-card'; tip='a0a8a71a19f5e3f91682d326263f3e20cac51b31'; base='c392932fae088f295c3f13a1824fe08a7bb3f770'},
  @{branch='review/oct25-41923-snapshot-2026-12-03'; tip='b091be6890301756dc5a807d245e3ec274f42c14'; base='c392932fae088f295c3f13a1824fe08a7bb3f770'},
  @{branch='glm8474-fixes'; tip='ccfb2478ede3ed8e55f07f82ae828deabbeb3847'; base='c392932fae088f295c3f13a1824fe08a7bb3f770'}
)
$results=@{}
foreach($ch in $chains){
  $commits = @(& git -C $m rev-list --reverse --topo-order ($ch.base + '..' + $ch.tip))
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
  $results[$ch.branch] = $map[$ch.tip]
  Write-Output ("{0} => {1}" -f $ch.branch, $map[$ch.tip].Substring(0,8))
}
if(Test-Path $idx){ Remove-Item $idx -Force }
if(Test-Path $tmpf){ Remove-Item $tmpf -Force }
$results | ConvertTo-Json | Set-Content 'C:\Users\D\mavis-outlier\tools\mavis-argon-map.json' -Encoding UTF8
Write-Output 'ARGON MAP2 WRITTEN'