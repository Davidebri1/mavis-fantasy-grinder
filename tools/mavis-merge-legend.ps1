$ErrorActionPreference='SilentlyContinue'
$rows = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-merge-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$res = @{}
foreach ($r in $rows) {
  foreach ($m in $r.merges) {
    $k = $m.result
    if ($res.ContainsKey($k)) { $res[$k]++ } else { $res[$k] = 1 }
  }
}
$res.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object { Write-Output ($_.Value.ToString() + ' x ' + $_.Key) }
Write-Output '--- repos with a real merge ---'
foreach ($r in $rows) {
  foreach ($m in $r.merges) {
    if ($m.result -notmatch 'NOT merged|not merged') { Write-Output ($r.repo + ' :: ' + $m.branch + ' :: ' + $m.result) }
  }
}
