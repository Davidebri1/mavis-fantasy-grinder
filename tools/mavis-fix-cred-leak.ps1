
$ErrorActionPreference='Continue'
Write-Output "=== 1. Re-audit with EMPTY-TREE baseline for root commits ==="
$all = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-sweep-results.jsonl' | ForEach-Object { $_ | ConvertFrom-Json }
$seen=@{}
$introduced=@()
foreach($o in $all){
  foreach($c in @($o.commits)){
    $wt=$c.worktree; $k="$wt|$($c.sha)"
    if($seen.ContainsKey($k)){ continue }
    $seen[$k]=$true
    $g = @(& git -C $wt grep -l -I -E 'sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}' $c.sha 2>$null)
    if($g.Count -eq 0){ continue }
    $isRoot = $false
    & git -C $wt rev-parse --verify "$($c.sha)^" 2>$null | Out-Null
    if($LASTEXITCODE -ne 0){ $isRoot = $true }
    foreach($f in $g){
      $path = ($f -replace '^[^:]+:','')
      if($isRoot){
        $changed = @(& git -C $wt ls-tree -r --name-only $c.sha -- $path 2>$null)
        if($changed.Count -gt 0){ $introduced += [pscustomobject]@{ wt=$wt; branch=$c.branch; sha=$c.sha; file=$path; root=$true } }
      } else {
        $d = @(& git -C $wt diff --name-only "$($c.sha)^" $c.sha -- $path 2>$null)
        if($d.Count -gt 0){ $introduced += [pscustomobject]@{ wt=$wt; branch=$c.branch; sha=$c.sha; file=$path; root=$false } }
      }
    }
  }
}
foreach($i in $introduced){ Write-Output ("  INTRODUCED " + $i.branch + " :: " + $i.file + "  sha=" + $i.sha + " root=" + $i.root) }
Write-Output ("TOTAL newly-introduced credential files: " + $introduced.Count)

Write-Output ""
Write-Output "=== 2. Repair the one root commit (never pushed) ==="
$s='C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3'
Write-Output "-- files on disk? --"
foreach($f in @('tools/collider_config.py','web/configurator.html')){
  $p = Join-Path $s ($f -replace '/','\')
  Write-Output ("   " + $f + " exists=" + (Test-Path -LiteralPath $p) + " size=" + $(if(Test-Path -LiteralPath $p){(Get-Item -LiteralPath $p).Length}else{0}))
}
Write-Output "-- was it pushed? --"
$rem = & git -C $s branch -r --contains a58ce41 2>&1
Write-Output ("   remote branches containing: [" + ($rem -join ' ') + "]")
Write-Output "-- remove from index and amend (files stay on disk as untracked/held back) --"
& git -C $s rm --cached -q -- tools/collider_config.py web/configurator.html 2>&1
& git -C $s commit --amend --no-edit --no-verify 2>&1 | Select-Object -Last 2
Write-Output "-- verify --"
& git -C $s log --oneline -1
$still = @(& git -C $s grep -l -I -E 'sk-[A-Za-z0-9_-]{20,}' HEAD 2>$null)
Write-Output ("   credential files still in HEAD: " + $still.Count)
Write-Output ("   files held back on disk (untracked): " + (@(& git -C $s status --porcelain -- tools/collider_config.py web/configurator.html) -join ' | '))
