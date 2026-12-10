$ErrorActionPreference='Continue'
$c='C:\Users\D\Documents\Codex\2026-12-07\how-can-you-help-me-what\work\Collider-8437'
Write-Output ('branch: ' + ((& git -C $c rev-parse --abbrev-ref HEAD) -join ''))
Write-Output ('remotes: ' + ((@(git -C $c remote)) -join ','))
$u=@(git -C $c ls-files --others --exclude-standard)
Write-Output ('untracked: ' + $u.Count)
Write-Output '--- top-level untracked ---'
$u | ForEach-Object { ($_ -split '/')[0] } | Sort-Object -Unique | ForEach-Object { Write-Output ('   ' + $_) }
Write-Output '--- total size ---'
$tot=0; foreach($f in $u){ $p=Join-Path $c ($f -replace '/','\'); if(Test-Path -LiteralPath $p -PathType Leaf){ $tot += (Get-Item -LiteralPath $p).Length } }
Write-Output ('bytes: ' + $tot)