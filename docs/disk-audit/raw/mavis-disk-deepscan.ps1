$ErrorActionPreference='Continue'
$out='C:\Users\D\mavis-outlier\docs\disk-audit\raw'
New-Item -ItemType Directory -Force -Path $out | Out-Null

function Dump($obj,$file){ $obj | Export-Csv "$out\$file" -NoTypeInformation -Encoding UTF8 }

# ---- 1. antigravity top level ----
$root='C:\Users\D\.gemini\antigravity'
$rows=@()
Get-ChildItem $root -Force | ForEach-Object {
  if ($_.PSIsContainer) {
    $s = Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum
    $rows += [pscustomobject]@{Name=$_.Name;Type='DIR';Bytes=$s.Sum;Files=$s.Count;MB=[math]::Round($s.Sum/1MB,2)}
  } else {
    $rows += [pscustomobject]@{Name=$_.Name;Type='FILE';Bytes=$_.Length;Files=1;MB=[math]::Round($_.Length/1MB,2)}
  }
}
Dump ($rows | Sort-Object Bytes -Descending) 'antigravity-toplevel.csv'

# ---- 2. antigravity level-2 dirs (dirs only, depth 2) ----
$rows2=@()
Get-ChildItem $root -Directory -Force | ForEach-Object {
  Get-ChildItem $_.FullName -Force | ForEach-Object {
    if ($_.PSIsContainer) {
      $s = Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum
      $rows2 += [pscustomobject]@{Parent=$_.Parent.FullName;Name=$_.Name;Bytes=$s.Sum;Files=$s.Count;MB=[math]::Round($s.Sum/1MB,2)}
    } else {
      $rows2 += [pscustomobject]@{Parent=$_.Parent.FullName;Name=$_.Name;Bytes=$_.Length;Files=1;MB=[math]::Round($_.Length/1MB,2)}
    }
  }
}
Dump ($rows2 | Sort-Object Bytes -Descending) 'antigravity-level2.csv'

# ---- 3. conversations folder detail ----
$conv='C:\Users\D\.gemini\antigravity\conversations'
$cf = Get-ChildItem $conv -File -Force -ErrorAction SilentlyContinue
$ext = $cf | Group-Object Extension | ForEach-Object { [pscustomobject]@{Ext=$_.Name;Count=$_.Count;Bytes=(($_.Group|Measure-Object Length -Sum).Sum);MB=[math]::Round((($_.Group|Measure-Object Length -Sum).Sum)/1MB,2)} }
Dump ($ext | Sort-Object Bytes -Descending) 'antigravity-conv-ext.csv'
$cf | Select-Object @{n='MB';e={[math]::Round($_.Length/1MB,2)}}, Name, LastWriteTime, CreationTime | Sort-Object MB -Descending | Export-Csv "$out\antigravity-conv-files.csv" -NoTypeInformation -Encoding UTF8
'CONV count=' + $cf.Count + ' bytes=' + (($cf|Measure-Object Length -Sum).Sum) | Out-File "$out\conv-summary.txt" -Encoding UTF8

# ---- 4. opencode ----
$oc='C:\Users\D\.local\share\opencode'
$ocf = Get-ChildItem $oc -Recurse -File -Force -ErrorAction SilentlyContinue
$ocf | Select-Object @{n='MB';e={[math]::Round($_.Length/1MB,2)}}, Bytes, FullName, LastWriteTime | Sort-Object Bytes -Descending | Export-Csv "$out\opencode-files.csv" -NoTypeInformation -Encoding UTF8
$orows=@()
Get-ChildItem $oc -Force | ForEach-Object {
  if ($_.PSIsContainer) {
    $s = $ocf | Where-Object { $_.FullName -like ($_.FullName + '\*') }
    $orows += [pscustomobject]@{Name=$_.Name;Type='DIR';MB=[math]::Round((($s|Measure-Object Bytes -Sum).Sum)/1MB,2);Files=$s.Count}
  } else {
    $orows += [pscustomobject]@{Name=$_.Name;Type='FILE';MB=[math]::Round($_.Length/1MB,2);Files=1}
  }
}
Dump ($orows | Sort-Object MB -Descending) 'opencode-toplevel.csv'
'OPENCODE files=' + $ocf.Count + ' bytes=' + (($ocf|Measure-Object Bytes -Sum).Sum) | Out-File "$out\opencode-summary.txt" -Encoding UTF8

# ---- 5. worktree second level ----
$wt=Join-Path $oc 'worktree'
$wrows=@()
if (Test-Path $wt) {
  Get-ChildItem $wt -Force | ForEach-Object {
    if ($_.PSIsContainer) {
      $s = Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum
      $wrows += [pscustomobject]@{Name=$_.Name;MB=[math]::Round($s.Sum/1MB,2);Files=$s.Count}
    } else { $wrows += [pscustomobject]@{Name=$_.Name;MB=[math]::Round($_.Length/1MB,2);Files=1} }
  }
}
Dump ($wrows | Sort-Object MB -Descending) 'opencode-worktree-level2.csv'

# ---- 6. snapshot second level ----
$sn=Join-Path $oc 'snapshot'
$srows=@()
if (Test-Path $sn) {
  Get-ChildItem $sn -Force | ForEach-Object {
    if ($_.PSIsContainer) {
      $s = Get-ChildItem $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum
      $srows += [pscustomobject]@{Name=$_.Name;MB=[math]::Round($s.Sum/1MB,2);Files=$s.Count}
    } else { $srows += [pscustomobject]@{Name=$_.Name;MB=[math]::Round($_.Length/1MB,2);Files=1} }
  }
}
Dump ($srows | Sort-Object MB -Descending) 'opencode-snapshot-level2.csv'

# ---- 7. drives + DriveFS ----
$dr = Get-PSDrive -PSProvider FileSystem | ForEach-Object { [pscustomobject]@{Name=$_.Name;Root=$_.Root;UsedGB=[math]::Round($_.Used/1GB,2);FreeGB=[math]::Round($_.Free/1GB,2)} }
Dump $dr 'drives.csv'
$dl=@()
foreach($p in @('H:\','P:\','C:\Users\D\Google Drive Streaming')){
  if (Test-Path $p){ $dl += [pscustomobject]@{Path=$p;Name='(root)';Mode='dir'}; Get-ChildItem $p -Force -ErrorAction SilentlyContinue | ForEach-Object { $dl += [pscustomobject]@{Path=$p;Name=$_.Name;Mode=$(if($_.PSIsContainer){'dir'}else{'file'})} } }
  else { $dl += [pscustomobject]@{Path=$p;Name='(absent)';Mode='-'} }
}
Dump $dl 'driveroot.csv'
'ALLDONE' | Out-File "$out\DONE.txt" -Encoding UTF8
