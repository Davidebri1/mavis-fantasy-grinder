$ErrorActionPreference='Continue'
$pats='sk-[A-Za-z0-9]{20,}|gsk_[A-Za-z0-9]{20,}|GOCSPX-[A-Za-z0-9_-]{10,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|ghp_[A-Za-z0-9]{30,}|[0-9]{10,}-[a-z0-9]+\.apps\.googleusercontent\.com'
$repos=@(
'C:\Users\D\Documents\Codex\2026-12-07\how-can-you-help-me-what\work\Collider-8437',
'C:\Users\D\Documents\gauntlet',
'C:\Users\D\Documents\collider_unified_7423',
'C:\Users\D\Documents\mavis-flutter-app-cloud-workspace-2026-12-07\mavis',
'C:\Users\D\mavis-outlier'
)
foreach($r in $repos){
  Write-Output ('=== ' + $r)
  $files=@(git -C $r ls-files --others --exclude-standard 2>$null)
  Write-Output ('  untracked files: ' + $files.Count)
  $n=0
  foreach($f in $files){
    $full=Join-Path $r ($f -replace '/','\')
    if(-not (Test-Path -LiteralPath $full -PathType Leaf)){ continue }
    $len=(Get-Item -LiteralPath $full).Length
    if($len -gt 3MB){ continue }
    try{$t=[IO.File]::ReadAllText($full)}catch{continue}
    $c=[regex]::Matches($t,$pats).Count
    if($c -gt 0){ Write-Output ("  SECRET {0} :: {1}" -f $f,$c); $n++ }
  }
  Write-Output ('  secret-bearing untracked files: ' + $n)
}