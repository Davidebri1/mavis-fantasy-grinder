
$ErrorActionPreference='Continue'
$f='C:\Users\D\mavis-outlier\tools\mavis-sweep-pushmerge.ps1'
$txt = Get-Content $f -Raw
# The bug: a nested @(... | ForEach-Object { ($_ -split '...')[-1] }) expression inside
# an ordered hashtable value, split across lines, confused the parser.
$old = @"
        $cf=(($mt | Select-Object -Skip 1 | Where-Object { $_ -match '\s' } | Select-Object -First 8 | ForEach-Object { ($_ -split '\s+')[-1] }) -join ', '
"@
$new = @"
        $cfParts = @($mt | Select-Object -Skip 1 | Where-Object { $_ -match '\s' } | Select-Object -First 8)
        $cfNames = @()
        foreach ($line in $cfParts) { $cfNames += (($line -split '\s+')[-1]) }
        $cf = ($cfNames -join ', ')
"@
if($txt.Contains($old.TrimEnd())){
  $txt = $txt.Replace($old.TrimEnd(), $new.TrimEnd())
  Write-Output "PATCH APPLIED"
} else {
  Write-Output "PATCH TARGET NOT FOUND - dumping line 116 for manual fix"
}
Set-Content -Path $f -Value $txt -Encoding UTF8
# verify parse
$errors=$null; $tokens=$null
[System.Management.Automation.Language.Parser]::ParseFile($f,[ref]$tokens,[ref]$errors) | Out-Null
if($errors.Count -eq 0){ Write-Output "PARSE OK" } else { foreach($e in $errors){ Write-Output ("LINE " + $e.Extent.StartLineNumber + ": " + $e.Message) } }
