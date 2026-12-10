
$ErrorActionPreference='Continue'
Write-Output "=== A. Did sweep commits introduce NEW key material? (parent vs commit) ==="
$cases = @(
 @{repo='C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3'; sha='a58ce41'; file='tools/collider_config.py'},
 @{repo='C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3'; sha='a58ce41'; file='web/configurator.html'},
 @{repo='C:\Users\D\Documents\collider_flutter__CLAUDE_live-models-consensus_20260927'; sha='074bd76'; file='tools/collider_config.py'},
 @{repo='C:\Users\D\Documents\collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023'; sha='d7358c8'; file='tools/collider_config.py'}
)
foreach($c in $cases){
  $repo=$c.repo; $sha=$c.sha; $file=$c.file
  $spec = "$($sha):$($file)"
  $specP = "$($sha)^:$($file)"
  $inCommit = & git -C $repo show $spec 2>$null
  $inParent = & git -C $repo show $specP 2>$null
  $k1 = @($inCommit | Select-String -Pattern 'sk-[A-Za-z0-9_-]{16,}')
  $k0 = @($inParent | Select-String -Pattern 'sk-[A-Za-z0-9_-]{16,}')
  Write-Output ("  " + (Split-Path $repo -Leaf) + " :: " + $file)
  Write-Output ("      parent keys=" + $k0.Count + "  sweep-commit keys=" + $k1.Count)
  if($k1.Count -gt 0){
    $p1 = @($k1 | ForEach-Object { $_.Matches.Value }) | Sort-Object -Unique
    $p0 = @($k0 | ForEach-Object { $_.Matches.Value }) | Sort-Object -Unique
    $new=0
    foreach($v in $p1){ if($p0 -notcontains $v){ $new++ } }
    Write-Output ("      distinct: parent=" + $p0.Count + " commit=" + $p1.Count + " NEW=" + $new)
  }
}
Write-Output ""
Write-Output "=== B. remotes + push state of scratch repo already pushed ==="
$s='C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3'
& git -C $s remote -v
Write-Output "-- branches containing the sweep commit --"
& git -C $s branch -r --contains a58ce41 2>&1
Write-Output ""
Write-Output "=== C. EXACT PowerShell parse errors in the push/merge script ==="
$errors=$null; $tokens=$null
[System.Management.Automation.Language.Parser]::ParseFile('C:\Users\D\mavis-outlier\tools\mavis-sweep-pushmerge.ps1',[ref]$tokens,[ref]$errors) | Out-Null
foreach($e in $errors){ Write-Output ("  LINE " + $e.Extent.StartLineNumber + " COL " + $e.Extent.StartColumnNumber + ": " + $e.Message) }
