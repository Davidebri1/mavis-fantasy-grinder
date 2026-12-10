$ErrorActionPreference='Continue'
$out='C:\Users\D\mavis-outlier\docs\disk-audit\raw'
$targets = @(
 @{label='Diablo IV'; path='C:\Program Files (x86)\Diablo IV'},
 @{label='Antigravity IDE'; path='C:\Users\D\.gemini\antigravity'},
 @{label='uv cache'; path='C:\Users\D\AppData\Local\uv\cache'},
 @{label='Claude VM bundles'; path='C:\Users\D\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\vm_bundles'},
 @{label='Google (Chrome+DriveFS+Gemini)'; path='C:\Users\D\AppData\Local\Google'},
 @{label='opencode scratch'; path='C:\Users\D\.local\share\opencode'},
 @{label='Unsloth weights'; path='C:\Users\D\.unsloth'},
 @{label='Installed programs'; path='C:\Users\D\AppData\Local\Programs'},
 @{label='Microsoft (VSCode/Edge)'; path='C:\Users\D\AppData\Local\Microsoft'},
 @{label='LM Studio'; path='C:\Users\D\.lmstudio'},
 @{label='Downloads'; path='C:\Users\D\Downloads'},
 @{label='AppData Roaming'; path='C:\Users\D\AppData\Roaming'},
 @{label='Documents (all trees)'; path='C:\Users\D\Documents'},
 @{label='collider-bg-pipeline'; path='C:\Users\D\.collider-bg-pipeline'},
 @{label='Pictures'; path='C:\Users\D\Pictures'},
 @{label='dartServer cache'; path='C:\Users\D\AppData\Local\.dartServer'},
 @{label='Temp'; path='C:\Users\D\AppData\Local\Temp'},
 @{label='Packages (UWP)'; path='C:\Users\D\AppData\Local\Packages'},
 @{label='hermes runtime'; path='C:\Users\D\AppData\Local\hermes'},
 @{label='Pub cache'; path='C:\Users\D\AppData\Local\Pub'},
 @{label='npm cache'; path='C:\Users\D\AppData\Local\npm-cache'},
 @{label='CapCut'; path='C:\Users\D\AppData\Local\CapCut'},
 @{label='Figma Local'; path='C:\Users\D\AppData\Local\Figma'},
 @{label='Figma Roaming'; path='C:\Users\D\AppData\Roaming\Figma'},
 @{label='JetBrains'; path='C:\Users\D\AppData\Local\JetBrains'},
 @{label='Movies (Figma fig)'; path='C:\Users\D\Movies'},
 @{label='Desktop'; path='C:\Users\D\Desktop'},
 @{label='flutter SDK'; path='C:\Users\D\flutter'},
 @{label='Google Drive Streaming mirror'; path='C:\Users\D\Google Drive Streaming'},
 @{label='openchamber speech models'; path='C:\Users\D\.config\openchamber\speech-models'},
 @{label='kiro'; path='C:\Users\D\.kiro'},
 @{label='cognee-plugin'; path='C:\Users\D\.cognee-plugin'},
 @{label='agent-browser'; path='C:\Users\D\.agent-browser'},
 @{label='mavis-outlier workspace'; path='C:\Users\D\mavis-outlier'},
 @{label='codex'; path='C:\Users\D\.codex'},
 @{label='vscode'; path='C:\Users\D\.vscode'},
 @{label='stray node_modules'; path='C:\Users\D\node_modules'},
 @{label='Recycle Bin'; path='C:\$Recycle.Bin'},
 @{label='Windows'; path='C:\Windows'},
 @{label='Program Files'; path='C:\Program Files'},
 @{label='ProgramData'; path='C:\ProgramData'}
)
$results = @()
foreach($t in $targets){
  if(-not (Test-Path -LiteralPath $t.path)){ $results += [pscustomobject]@{label=$t.label; path=$t.path; status='MISSING'}; continue }
  $sw=[Diagnostics.Stopwatch]::StartNew()
  $files = @(Get-ChildItem -LiteralPath $t.path -Recurse -File -Force -ErrorAction SilentlyContinue)
  $total = ($files | Measure-Object Length -Sum).Sum
  $count = $files.Count
  $topFiles = @($files | Sort-Object Length -Descending | Select-Object -First 12 @{n='MB';e={[math]::Round($_.Length/1MB,2)}}, FullName)
  $prefix = $t.path.TrimEnd('\') + '\'
  $childAgg = @{}
  foreach($f in $files){
    $rel = $f.FullName.Substring($prefix.Length)
    $i = $rel.IndexOf('\')
    $child = if($i -lt 0){'(root files)'}else{$rel.Substring(0,$i)}
    if($childAgg.ContainsKey($child)){ $childAgg[$child] += $f.Length } else { $childAgg[$child] = $f.Length }
  }
  $children = @($childAgg.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 12 @{n='MB';e={[math]::Round($_.Value/1MB,2)}}, @{n='Path';e={$prefix + $_.Key}})
  $results += [pscustomobject]@{label=$t.label; path=$t.path; status='OK'; totalMB=[math]::Round($total/1MB,1); fileCount=$count; topFiles=$topFiles; children=$children; seconds=[math]::Round($sw.Elapsed.TotalSeconds,1)}
  ('{0} :: {1} MB :: {2} files :: {3}s' -f $t.label, [math]::Round($total/1MB,1), $count, [math]::Round($sw.Elapsed.TotalSeconds,1)) | Out-File "$out\breakdown-progress.txt" -Append -Encoding UTF8
}
$results | Export-Clixml "$out\biggroup-breakdown.xml"
$md = @()
foreach($r in $results){
  $md += ('## ' + $r.label + '  |  ' + $r.path + '  |  ' + $r.status + $(if($r.totalMB){'  |  ' + $r.totalMB + ' MB  |  ' + $r.fileCount + ' files'}else{''}))
  if($r.children){ $md += ''; $md += '**Largest immediate subfolders**'; foreach($c in $r.children){ $md += ('- ' + $c.MB + ' MB  ' + $c.Path) } }
  if($r.topFiles){ $md += ''; $md += '**Largest files**'; foreach($f in $r.topFiles){ $md += ('- ' + $f.MB + ' MB  ' + $f.FullName) } }
  $md += ''
}
$md | Out-File "$out\biggroup-breakdown.md" -Encoding UTF8
'BREAKDOWN_DONE' | Out-File "$out\DONE-breakdown.txt" -Encoding UTF8
