$ErrorActionPreference='Stop'
$csv = Import-Csv 'C:\Users\D\mavis-outlier\docs\mavis-git-closeout-table.csv'
$arr = @()
foreach ($r in $csv) { $arr += [pscustomobject]@{ repo=$r.repo; path=$r.repo_path; branch=$r.branch; what=$r.what_was_committed; pushed=$r.pushed_where; merged=$r.merged; left=$r.what_is_left; state=$r.state } }
$arr | ConvertTo-Json -Depth 3 | Set-Content -Path 'C:\Users\D\mavis-outlier\tools\mavis-closeout-table.json' -Encoding UTF8
Write-Output ('json rows: ' + $arr.Count)
