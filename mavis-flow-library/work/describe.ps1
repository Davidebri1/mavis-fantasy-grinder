param([string]$Img, [string]$PromptFile)
$ErrorActionPreference='Continue'
$raw = (& mcode-tools upload_temp_url $Img 2>$null | Out-String)
$i = $raw.IndexOf('{')
if ($i -lt 0) { Write-Output '{"error":"upload failed"}'; exit 1 }
$up = $raw.Substring($i) | ConvertFrom-Json
$prompt = [IO.File]::ReadAllText($PromptFile)
$body = @{ image_info = @(@{ url = $up.temp_url; prompt = $prompt }) }
$json = $body | ConvertTo-Json -Depth 6
$tmp = Join-Path $env:TEMP ('desc-' + [guid]::NewGuid().ToString('N') + '.json')
$enc = New-Object System.Text.UTF8Encoding($false)
[IO.File]::WriteAllText($tmp, $json, $enc)
$out = (& mcode-tools connector call connector__matrix__describe_images --args-file $tmp 2>$null | Out-String)
Remove-Item $tmp -Force -ErrorAction SilentlyContinue
$j = $out.Substring($out.IndexOf('{')) | ConvertFrom-Json
Write-Output $j.results[0].description
