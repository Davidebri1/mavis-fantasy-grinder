
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
$zone='1ffec36f30bfb60f2f121a013df49b0f'
try {
  $r = Invoke-RestMethod -Method 'PUT' -Uri "https://api.cloudflare.com/client/v4/zones/$zone/settings/email_address_obfuscation" -Headers $hdr -ContentType 'application/json' -Body '{"value":"off"}'
  Write-Output ("SET => " + $r.result.value)
} catch {
  $m=''; if ($_.ErrorDetails -and $_.ErrorDetails.Message){$m=$_.ErrorDetails.Message}; if(-not $m){$m=$_.Exception.Message}
  Write-Output ("SET ERR: " + $m)
}
try {
  $g = Invoke-RestMethod -Method 'GET' -Uri "https://api.cloudflare.com/client/v4/zones/$zone/settings/email_address_obfuscation" -Headers $hdr
  Write-Output ("GET => " + $g.result.value)
} catch {
  $m=''; if ($_.ErrorDetails -and $_.ErrorDetails.Message){$m=$_.ErrorDetails.Message}; if(-not $m){$m=$_.Exception.Message}
  Write-Output ("GET ERR: " + $m)
}
