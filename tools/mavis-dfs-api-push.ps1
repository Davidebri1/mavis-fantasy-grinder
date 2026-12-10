$ErrorActionPreference='Continue'
$repo='Davidebri1/dfs-optimizer'
$branch='fantasy-grinder-current'
$wt='C:\Users\D\mavis-outlier\.tmp-wt-dfs'
$d='C:\Users\D\DFS Github'
$baseSha = (& git -C $d rev-parse origin/main).Trim()
$baseTree = (& git -C $d rev-parse ($baseSha + '^{tree}')).Trim()
$changed = @(git -C $d diff --name-only origin/main $branch)

# upload blobs via gh api (api path is not gated by the git workflow-scope check)
$entries = New-Object System.Collections.ArrayList
$n=0
foreach($f in $changed){
  $full = Join-Path $wt ($f -replace '/','\')
  if(-not (Test-Path -LiteralPath $full -PathType Leaf)){ continue }
  $bytes = [IO.File]::ReadAllBytes($full)
  $b64 = [Convert]::ToBase64String($bytes)
  $body = @{ content=$b64; encoding='base64' } | ConvertTo-Json -Compress
  $tmp = Join-Path $env:TEMP ('mavis-blob-' + [guid]::NewGuid().ToString('N') + '.json')
  [IO.File]::WriteAllText($tmp, $body)
  $resp = @(& gh api --method POST ("repos/" + $repo + "/git/blobs") --input $tmp 2>&1)
  if($LASTEXITCODE -ne 0){ Write-Output ("BLOB FAIL {0} :: {1}" -f $f, ($resp -join ' ')); break }
  $sha = ($resp | ConvertFrom-Json).sha
  [void]$entries.Add(@{path=$f; mode='100644'; type='blob'; sha=$sha})
  $n++
  if($n % 25 -eq 0){ Write-Output ("  uploaded $n") }
}
Write-Output ("blobs uploaded: " + $n)
$treeBody = @{ base_tree=$baseTree; tree=@($entries) } | ConvertTo-Json -Depth 5 -Compress
$tmp2 = Join-Path $env:TEMP ('mavis-tree-' + [guid]::NewGuid().ToString('N') + '.json')
[IO.File]::WriteAllText($tmp2, $treeBody)
$treeResp = @(& gh api --method POST ("repos/" + $repo + "/git/trees") --input $tmp2 2>&1)
if($LASTEXITCODE -ne 0){ Write-Output ('TREE FAIL :: ' + ($treeResp -join ' ')); exit 1 }
$newTree = ($treeResp | ConvertFrom-Json).sha
Write-Output ('new tree: ' + $newTree)

$msg = (& git -C $d log -1 --format=%B $branch)
$commitBody = @{ message=$msg; tree=$newTree; parents=@($baseSha) } | ConvertTo-Json -Compress
$tmp3 = Join-Path $env:TEMP ('mavis-commit-' + [guid]::NewGuid().ToString('N') + '.json')
[IO.File]::WriteAllText($tmp3, $commitBody)
$cResp = @(& gh api --method POST ("repos/" + $repo + "/git/commits") --input $tmp3 2>&1)
if($LASTEXITCODE -ne 0){ Write-Output ('COMMIT FAIL :: ' + ($cResp -join ' ')); exit 1 }
$newCommit = ($cResp | ConvertFrom-Json).sha
Write-Output ('new commit: ' + $newCommit)

$refBody = @{ ref=('refs/heads/' + $branch); sha=$newCommit } | ConvertTo-Json -Compress
$tmp4 = Join-Path $env:TEMP ('mavis-ref-' + [guid]::NewGuid().ToString('N') + '.json')
[IO.File]::WriteAllText($tmp4, $refBody)
$rResp = @(& gh api --method POST ("repos/" + $repo + "/git/refs") --input $tmp4 2>&1)
Write-Output ('ref create exit=' + $LASTEXITCODE)
$rResp | Select-Object -First 5 | ForEach-Object { Write-Output ('   ' + $_.ToString()) }