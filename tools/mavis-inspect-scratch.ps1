$ErrorActionPreference='Continue'
$p='C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch\push_8474_clean_v3'
Write-Output ('has .gitignore: ' + (Test-Path (Join-Path $p '.gitignore')))
if(Test-Path (Join-Path $p '.gitignore')){ Get-Content (Join-Path $p '.gitignore') | Select-Object -First 20 }
Write-Output '--- other scratch repos in that dir ---'
$d='C:\Users\D\.gemini\antigravity\brain\7d4cdbcc-e3c1-4eb4-808e-83535c6517b1\scratch'
Get-ChildItem $d -Directory | ForEach-Object { $rp=$_.FullName; $br=(@(git -C $rp symbolic-ref --short HEAD 2>$null) -join ''); $d2=(@(git -C $rp status --porcelain 2>$null)).Count; Write-Output ("  {0} :: branch={1} dirty={2}" -f $_.Name,$br,$d2) }