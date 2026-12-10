$ErrorActionPreference='Stop'
$NL=[char]10
$raw='C:\Users\D\mavis-outlier\docs\disk-audit\raw'
$doc="$raw\sec1-antigravity.md"
$enc = New-Object System.Text.UTF8Encoding($false)
function ReadText($p){ [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8) }

$body = @()
$body += (ReadText "$raw\sec1-antigravity.md")
$body += $NL
$body += (ReadText "$raw\sec2-opencode.md")
$body += $NL
$body += (ReadText "$raw\sec3-push.md")
$body += $NL
$body += (ReadText "$raw\sec4-upload.md")
$body += $NL
$body += (ReadText "$raw\sec5-head.md")

$bd = ReadText "$raw\mavis-biggroup-breakdown-2026-12-10.md"
$lines = $bd -split "\r?\n"
$rows = @()
$i=0
while($i -lt $lines.Count){
  $l = $lines[$i]
  if($l -match '^## (.+?)\s+\|\s+(.+?)\s+\|\s+(\S+)\s+\|\s+([\d\.]+) MB\s+\|\s+([\d,]+) files'){
    $label=$Matches[1]; $path=$Matches[2]; $tot=$Matches[4]; $files=$Matches[5]
    $topFolder=''; $topFile=''
    $mode=''
    $j=$i+1
    while($j -lt $lines.Count -and $lines[$j] -notmatch '^## '){
      $ln = $lines[$j]
      if($ln -match '^\*\*Largest immediate subfolders\*\*'){ $mode='f'; $j++; continue }
      if($ln -match '^\*\*Largest files\*\*'){ $mode='l'; $j++; continue }
      if($ln -match '^- ([\d\.]+) MB\s+(.+)$'){
        $p=$Matches[2]
        if($mode -eq 'f' -and $topFolder -eq ''){ $topFolder=$p }
        if($mode -eq 'l' -and $topFile -eq ''){ $topFile=$p }
      }
      $j++
    }
    $rows += [pscustomobject]@{label=$label; path=$path; tot=$tot; files=$files; topFolder=$topFolder; topFile=$topFile}
    $i=$j
  } else { $i++ }
}
$md = @()
$md += '| Group | Total MB | Files | Largest subfolder | Largest file |'
$md += '|---|---:|---:|---|---|'
foreach($r in $rows){
  $md += ('| ' + $r.label + ' | ' + $r.tot + ' | ' + $r.files + ' | ' + $r.topFolder + ' | ' + $r.topFile + ' |')
}
$body += ($md -join $NL)
$body += $NL
$body += '### 4.2 The detail, group by group'
$body += $NL
$body += $bd
$body += $NL
$body += (ReadText "$raw\sec6-verification.md")
[System.IO.File]::WriteAllText($doc, ($body -join ''), $enc)
'written bytes=' + (Get-Item $doc).Length
'rows=' + $rows.Count
