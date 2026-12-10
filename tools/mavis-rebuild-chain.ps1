$ErrorActionPreference='Continue'
$m='C:\Users\D\Documents\collider-source-Mimo'
$path='third_party/memex/lib/data/services/gemini_auth_service.dart'
$NL=[string][char]10
$chain=@('9b05972','df0cf2b','e6dc6da','85a8f0c','dbb4007','1f2c15c')
Write-Output '=== 1. secret check on first three commits ==='
foreach($c in @('9b05972','df0cf2b','e6dc6da')){
  $h = @(& git -C $m grep -l -I -E 'apps\.googleusercontent\.com|GOCSPX-[A-Za-z0-9_-]{10,}' $c 2>$null)
  Write-Output ('   ' + $c + ' secret files: ' + $h.Count)
}
Write-Output ''
Write-Output '=== 2. build fully-neutralised blob ==='
$current = & git -C $m show ('HEAD:' + $path) 2>$null
$txt = ($current -join $NL)
$oldId = ('const _clientId =' + $NL + "    'REDACTED.apps.googleusercontent.com';")
$newId = "const _clientId = String.fromEnvironment('GEMINI_OAUTH_CLIENT_ID');"
if($txt.Contains($oldId)){ $txt = $txt.Replace($oldId,$newId); Write-Output '   client ID neutralised' } else { Write-Output '   client ID pattern NOT FOUND'; $current | Select-Object -Skip 12 -First 8 | ForEach-Object { Write-Output ('      ' + $_) } }
$utf8 = New-Object System.Text.UTF8Encoding($false)
$blob = ($utf8.GetBytes($txt) | & git -C $m hash-object -w --stdin).Trim()
Write-Output ('   neutral blob = ' + $blob)
$chk = @(& git -C $m grep -l -I -E 'apps\.googleusercontent\.com|GOCSPX-' $blob 2>$null)
Write-Output ('   secret strings left in blob: ' + $chk.Count)
Write-Output ''
Write-Output '=== 3. rebuild chain ==='
$env:GIT_INDEX_FILE = Join-Path $env:TEMP ('mavis-rebuild-' + [guid]::NewGuid().ToString('N') + '.idx')
$newParent=$null
$rebuilt=@{}
foreach($c in $chain){
  $tree0 = (& git -C $m rev-parse ($c + '^{tree}') 2>$null)
  if(-not $tree0){ Write-Output ('   MISSING ' + $c); continue }
  & git -C $m read-tree $tree0 2>&1 | Out-Null
  $mode = & git -C $m ls-tree $tree0 -- $path 2>$null
  $newTree = $tree0
  if($mode){
    $m2 = ($mode -split '\s+')[0]
    & git -C $m update-index --cacheinfo ($m2 + ',' + $blob + ',' + $path) 2>&1 | Out-Null
    $newTree = (& git -C $m write-tree 2>$null).Trim()
  }
  $msg = (& git -C $m log -1 --pretty=format:%B $c 2>$null) -join $NL
  $env:GIT_AUTHOR_NAME = (& git -C $m log -1 --pretty=format:%an $c).Trim()
  $env:GIT_AUTHOR_EMAIL = (& git -C $m log -1 --pretty=format:%ae $c).Trim()
  $env:GIT_AUTHOR_DATE = (& git -C $m log -1 --pretty=format:%aI $c).Trim()
  $env:GIT_COMMITTER_NAME = $env:GIT_AUTHOR_NAME
  $env:GIT_COMMITTER_EMAIL = $env:GIT_AUTHOR_EMAIL
  $env:GIT_COMMITTER_DATE = $env:GIT_AUTHOR_DATE
  $parents = @(& git -C $m log -1 --pretty=format:%P $c 2>$null) -split ' '
  $pargs=@()
  if($newParent){ $pargs=@('-p',$newParent) } else { foreach($pp in $parents){ $pargs += @('-p',$pp) } }
  $newc = & git -C $m commit-tree $newTree @pargs -m $msg 2>&1
  if($LASTEXITCODE -eq 0){
    $newParent = $newc.Trim()
    $rebuilt[$c] = $newc.Trim()
    Write-Output ('   ' + $c + ' -> ' + $newc.Trim().Substring(0,8) + '  treeChanged=' + ($newTree -ne $tree0))
  } else { Write-Output ('   commit-tree FAILED ' + $c + ': ' + ($newc -join ' ')) }
}
Remove-Item -LiteralPath $env:GIT_INDEX_FILE -Force -ErrorAction SilentlyContinue
$env:GIT_INDEX_FILE=$null
Write-Output ''
if($rebuilt.ContainsKey('1f2c15c')){
  $tip=$rebuilt['1f2c15c']
  $h = @(& git -C $m grep -l -I -E 'apps\.googleusercontent\.com|GOCSPX-[A-Za-z0-9_-]{10,}' $tip 2>$null)
  Write-Output ('secret files in rebuilt tip: ' + $h.Count)
  $h | Select-Object -First 5
  $tip | Set-Content 'C:\Users\D\mavis-outlier\tools\mavis-rebuilt-tip.txt' -Encoding ascii
  Write-Output ('tip written: ' + $tip)
}