
$ErrorActionPreference = 'Continue'
$hdr = @{ Authorization = "Bearer $env:CLOUDFLARE_API_TOKEN" }
$acc = '2699adb1984283a8486bc169c8376a21'
function Try-Call($m,$u,$b){
  try {
    if ($b) { $r = Invoke-RestMethod -Method $m -Uri $u -Headers $hdr -ContentType 'application/json' -Body ($b | ConvertTo-Json -Compress -Depth 6) }
    else { $r = Invoke-RestMethod -Method $m -Uri $u -Headers $hdr }
    Write-Output ("OK $m $u => " + ($r | ConvertTo-Json -Compress -Depth 4).Substring(0,[Math]::Min(600,($r|ConvertTo-Json -Compress -Depth 4).Length)))
  } catch {
    $msg=''; if ($_.ErrorDetails -and $_.ErrorDetails.Message) { $msg=$_.ErrorDetails.Message }; if (-not $msg) { $msg=$_.Exception.Message }
    Write-Output ("FAIL $m $u => " + $msg)
  }
}
Try-Call 'POST' "https://api.cloudflare.com/client/v4/accounts/$acc/pages/projects/dreamtop/domains" @{ name = 'dreamtop.dpdns.org' }
