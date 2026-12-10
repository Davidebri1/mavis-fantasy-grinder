$ErrorActionPreference='Continue'
$pats='sk-[A-Za-z0-9]{20,}|gsk_[A-Za-z0-9]{20,}|GOCSPX-[A-Za-z0-9_-]{10,}|[0-9]{10,}-[a-z0-9]+\.apps\.googleusercontent\.com'
$cred=@('tools/collider_config.py','web/configurator.html','scripts/vision-config.ps1','third_party/memex/lib/data/services/gemini_auth_service.dart','dev/online_test/data/collider_config.json')
$repos=@(
'C:\Users\D\Documents\collider_commandcode',
'C:\Users\D\Documents\collider_crouton_alpha',
'C:\Users\D\Documents\collider_flutter__CLAUDE_live-models-consensus_20260927',
'C:\Users\D\Documents\collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023',
'C:\Users\D\Documents\collider_flutter_ARGON_6420',
'C:\Users\D\Documents\collider_flutter_ARGON_8474',
'C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA',
'C:\Users\D\Documents\collider_flutter_CLAUDE ARGON',
'C:\Users\D\Documents\collider_flutter_CLAUDE_20261020',
'C:\Users\D\Documents\collider_unified_7423',
'C:\Users\D\Documents\collider-source-Mimo',
'C:\Users\D\Documents\glm533flash-collider',
'C:\Users\D\Documents\mavis-collider-6420',
'C:\Users\D\Documents\The_Seer',
'C:\Users\D\Documents\The_Seer_GPT6'
)
foreach($r in $repos){
  $out=@()
  foreach($c in $cred){
    $h=@(git -C $r show ('HEAD:'+$c) 2>$null)
    $hs = if($h){ [regex]::Matches([string]::Join([string][char]10,$h),$pats).Count } else { 'NA' }
    $w=Join-Path $r ($c -replace '/','\')
    $ws = if(Test-Path -LiteralPath $w){ [regex]::Matches([IO.File]::ReadAllText($w),$pats).Count } else { 'NA' }
    if($hs -ne 0 -or $ws -ne 0){ $out += ("{0}[H={1},W={2}]" -f $c,$hs,$ws) }
  }
  Write-Output ((Split-Path $r -Leaf) + ' :: ' + $(if($out.Count){$out -join ' '}else{'clean'}))
}