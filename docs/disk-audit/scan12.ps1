
$ErrorActionPreference='SilentlyContinue'
Write-Output "=== Duplicate large files across Collider trees (>=5MB, same name+size) ==="
$roots = @('C:\Users\D\Documents\collider_flutter*','C:\Users\D\Documents\collider_*','C:\Users\D\Documents\The_Seer*','C:\Users\D\Documents\collider_unified*','C:\Users\D\Documents\glm533*','C:\Users\D\Documents\mavis-collider*','C:\Users\D\Documents\.mavis-review')
$all = @()
foreach($r in $roots){ $all += Get-ChildItem -Path $r -File -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { $_.Length -ge 5MB } }
$all | Group-Object -Property { '{0}|{1}' -f $_.Name, $_.Length } | Where-Object { $_.Count -gt 1 } |
  Sort-Object -Property @{Expression={ ($_.Group | Measure-Object Length -Sum).Sum - ($_.Group[0].Length) }} -Descending |
  Select-Object -First 20 | ForEach-Object {
    $g=$_.Group; $waste = ($g | Measure-Object Length -Sum).Sum - $g[0].Length
    '{0,10:N1} MB wasted | x{1,3} copies of {2}' -f ($waste/1MB), $g.Count, $g[0].Name }
Write-Output ""
Write-Output "=== Total files >=5MB under Documents ==="
$docs = Get-ChildItem 'C:\Users\D\Documents' -File -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { $_.Length -ge 5MB }
'{0} files, {1:N1} MB total' -f $docs.Count, ((($docs | Measure-Object Length -Sum).Sum)/1MB)
Write-Output ""
Write-Output "=== What are the biggest SINGLE files on C: user profile ==="
Get-ChildItem 'C:\Users\D' -File -Recurse -Force -ErrorAction SilentlyContinue -Depth 6 |
  Where-Object { $_.Length -gt 400MB } | Sort-Object Length -Descending | Select-Object -First 15 |
  ForEach-Object { '{0,10:N1} MB | {1}' -f ($_.Length/1MB), $_.FullName }
Write-Output 'DONE'
