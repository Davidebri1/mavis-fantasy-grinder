$ErrorActionPreference='Stop'
$m='C:\Users\D\Documents\collider-source-Mimo'
$authPath='third_party/memex/lib/data/services/gemini_auth_service.dart'
$myCommit='327f28f33a0d37bd9034b4252a2420beb4f89190'
$cleanParent='70a8c4a08e6e106602d38acff4851c80b196474d'
$idx = Join-Path $env:TEMP ('mavis-idx-' + [guid]::NewGuid().ToString('N'))
$env:GIT_INDEX_FILE = $idx
$tree = (& git -C $m rev-parse ($myCommit + '^{tree}') | Select-Object -First 1).Trim()
& git -C $m read-tree $tree | Out-Null
$cleanBlob = (& git -C $m rev-parse ($cleanParent + ':' + $authPath)).Trim()
$mode = '100644'
& git -C $m update-index --add --cacheinfo ($mode + ',' + $cleanBlob + ',' + $authPath) | Out-Null
$newTree = (& git -C $m write-tree | Select-Object -First 1).Trim()
Remove-Item Env:\GIT_INDEX_FILE -ErrorAction SilentlyContinue
if(Test-Path $idx){ Remove-Item $idx -Force }
Write-Output ('new tree: ' + $newTree)

$raw = & git -C $m cat-file commit $myCommit
$an=''; $ae=''; $ad=''; $cn=''; $ce=''; $cd=''
$msgArr = New-Object System.Collections.Generic.List[string]
$inMsg=$false
foreach($line in $raw){
  if($inMsg){ $msgArr.Add([string]$line); continue }
  if($line -match '^author (.*) <(.*)> (.*)$'){ $an=$Matches[1]; $ae=$Matches[2]; $ad=$Matches[3] }
  elseif($line -match '^committer (.*) <(.*)> (.*)$'){ $cn=$Matches[1]; $ce=$Matches[2]; $cd=$Matches[3] }
  elseif($line -eq ''){ $inMsg=$true }
}
$tmpf = Join-Path $env:TEMP ('mavis-msg-' + [guid]::NewGuid().ToString('N') + '.txt')
[IO.File]::WriteAllText($tmpf, (($msgArr -join [string][char]10) + [string][char]10))
$env:GIT_AUTHOR_NAME=$an; $env:GIT_AUTHOR_EMAIL=$ae; $env:GIT_AUTHOR_DATE=$ad
$env:GIT_COMMITTER_NAME=$cn; $env:GIT_COMMITTER_EMAIL=$ce; $env:GIT_COMMITTER_DATE=$cd
$newSha = (& git -C $m commit-tree $newTree -p $cleanParent -F $tmpf | Select-Object -First 1).Trim()
Remove-Item Env:\GIT_AUTHOR_NAME,Env:\GIT_AUTHOR_EMAIL,Env:\GIT_AUTHOR_DATE,Env:\GIT_COMMITTER_NAME,Env:\GIT_COMMITTER_EMAIL,Env:\GIT_COMMITTER_DATE -ErrorAction SilentlyContinue
Remove-Item $tmpf -Force
Write-Output ('new commit: ' + $newSha)
$pats='sk-[A-Za-z0-9]{20,}|gsk_[A-Za-z0-9]{20,}|GOCSPX-[A-Za-z0-9_-]{10,}|[0-9]{10,}-[a-z0-9]+\.apps\.googleusercontent\.com'
$bad=@(git -C $m grep -l -I -E $pats $newSha 2>$null)
Write-Output ('secret files in new commit: ' + $bad.Count)
$bad | ForEach-Object { Write-Output ('   ' + $_) }
$newSha | Set-Content 'C:\Users\D\mavis-outlier\tools\mavis-mimo-newtip.txt' -Encoding ascii