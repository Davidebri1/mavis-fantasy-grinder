$ErrorActionPreference='Continue'
$m='C:\Users\D\mavis-outlier'
$pats=@('sk-[A-Za-z0-9]{20,}','gsk_[A-Za-z0-9]{20,}','GOCSPX-[A-Za-z0-9_-]{10,}','AKIA[0-9A-Z]{16}','AIza[0-9A-Za-z_-]{30,}','ghp_[A-Za-z0-9]{30,}','-----BEGIN [A-Z ]*PRIVATE KEY-----')
$hits=0
$files = Get-ChildItem "$m\tools" -Recurse -File
foreach($f in $files){
  if($f.Length -ge 3MB){ continue }
  try{ $t=[IO.File]::ReadAllText($f.FullName) }catch{ continue }
  foreach($p in $pats){
    $c=[regex]::Matches($t,$p).Count
    if($c -gt 0){ Write-Output ("{0} :: {1} :: {2}" -f $f.FullName,$p,$c); $hits++ }
  }
}
Write-Output ("tools files scanned=" + $files.Count + " hitlines=" + $hits)
Write-Output '--- .scratch (non-binary) ---'
foreach($f in Get-ChildItem "$m\.scratch" -Recurse -File){
  if($f.Extension -eq '.xlsx' -or $f.Extension -eq '.docx'){ continue }
  try{ $t=[IO.File]::ReadAllText($f.FullName) }catch{ continue }
  foreach($p in $pats){
    $c=[regex]::Matches($t,$p).Count
    if($c -gt 0){ Write-Output ("{0} :: {1} :: {2}" -f $f.FullName,$p,$c) }
  }
}
Write-Output '--- tmp ---'
foreach($f in Get-ChildItem "$m\tmp" -Recurse -File){
  try{ $t=[IO.File]::ReadAllText($f.FullName) }catch{ continue }
  foreach($p in $pats){
    $c=[regex]::Matches($t,$p).Count
    if($c -gt 0){ Write-Output ("{0} :: {1} :: {2}" -f $f.FullName,$p,$c) }
  }
}
Write-Output '--- mavis-memex-report-page.png / docs new ---'
foreach($f in Get-ChildItem "$m\docs" -File){
  try{ $t=[IO.File]::ReadAllText($f.FullName) }catch{ continue }
  foreach($p in $pats){
    $c=[regex]::Matches($t,$p).Count
    if($c -gt 0){ Write-Output ("{0} :: {1} :: {2}" -f $f.FullName,$p,$c) }
  }
}