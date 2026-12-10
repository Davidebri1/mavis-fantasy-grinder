$ErrorActionPreference='Continue'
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
$hold='third_party/memex/lib/data/services/gemini_auth_service.dart'
foreach($r in $repos){
  $name=Split-Path $r -Leaf
  & git -C $r reset -q 2>&1 | Out-Null
  & git -C $r add -- 'third_party/memex' 2>&1 | Out-Null
  & git -C $r reset -q -- $hold 2>&1 | Out-Null
  $staged=@(git -C $r diff --cached --name-only)
  if($staged.Count -eq 0){ Write-Output ("$name :: nothing to commit"); continue }
  $branch=(& git -C $r rev-parse --abbrev-ref HEAD).Trim()
  $out=@(git -C $r commit -m 'closeout 2026-12-10: memex platform abstraction (mavis_platform.dart) and related service updates' 2>&1)
  $ok=($LASTEXITCODE -eq 0)
  Write-Output ("$name :: branch=$branch staged=$($staged.Count) commit=$ok")
  if(-not $ok){ $out | Select-Object -Last 2 | ForEach-Object { Write-Output ('    ' + $_.ToString().Trim()) } }
}