$ErrorActionPreference='Continue'
$g='C:\Users\D\Documents\gauntlet'
$gi = Join-Path $g '.gitignore'
$nl=[string][char]10
$lines=@(
'# Browser profile scratch (local state, caches, cookies - never tracked)',
'.tmp_chrome_profile2/',
'',
'# Editor scratch',
'.commandcode/',
'',
'# Flutter build output and tooling scratch',
'collider/.dart_tool/',
'collider/build/',
'collider/.flutter-plugins*',
'__pycache__/',
'*.log'
'')
$add=[string]::Join($nl,$lines)
[IO.File]::WriteAllText($gi,$add,(New-Object System.Text.UTF8Encoding($false)))
Write-Output 'GITIGNORE WRITTEN'
& git -C $g add -A 2>&1 | Out-Null
$staged=@(git -C $g diff --cached --name-only)
Write-Output ('staged: ' + $staged.Count)
$pats='sk-[A-Za-z0-9]{20,}|gsk_[A-Za-z0-9]{20,}|GOCSPX-[A-Za-z0-9_-]{10,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}'
$hits=0
foreach($f in $staged){
  $b=@(git -C $g show (':'+$f) 2>$null)
  if($b){ $cc=[regex]::Matches([string]::Join([string][char]10,$b),$pats).Count; if($cc -gt 0){ Write-Output ("SECRET {0} :: {1}" -f $f,$cc); $hits++ } }
}
Write-Output ('secret files staged: ' + $hits)