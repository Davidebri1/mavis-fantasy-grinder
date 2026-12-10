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
foreach($r in $repos){
  $name=Split-Path $r -Leaf
  $branch=(& git -C $r rev-parse --abbrev-ref HEAD).Trim()
  $remotes=@(git -C $r remote)
  if($remotes.Count -eq 0){ Write-Output ("$name :: NO REMOTE (branch $branch committed locally)"); continue }
  $rem=$remotes[0]
  $out=@(git -C $r push $rem ("refs/heads/"+$branch+":refs/heads/"+$branch) 2>&1)
  $ok=($LASTEXITCODE -eq 0)
  Write-Output ("[{0}] {1} :: {2}" -f $(if($ok){'OK '}else{'ERR'}), $name, $branch)
  if(-not $ok){ $out | Select-Object -Last 4 | ForEach-Object { Write-Output ('    ' + $_.ToString().Trim()) } }
}