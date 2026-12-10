$ErrorActionPreference='Continue'
$repos=@(
'C:\Users\D\Documents\collider_crouton_alpha',
'C:\Users\D\Documents\collider_flutter__CLAUDE_live-models-consensus_20260927',
'C:\Users\D\Documents\collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023',
'C:\Users\D\Documents\collider_flutter_ARGON_8474',
'C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA',
'C:\Users\D\Documents\collider_flutter_CLAUDE_20261020',
'C:\Users\D\Documents\collider-source-Mimo',
'C:\Users\D\Documents\glm533flash-collider',
'C:\Users\D\Documents\mavis-collider-6420',
'C:\Users\D\Documents\The_Seer',
'C:\Users\D\Documents\The_Seer_GPT6'
)
foreach($r in $repos){
  $name=Split-Path $r -Leaf
  $branch=(& git -C $r rev-parse --abbrev-ref HEAD).Trim()
  $rem=(& git -C $r remote | Select-Object -First 1)
  $ref="refs/remotes/$rem/$branch"
  & git -C $r merge-base --is-ancestor $ref HEAD 2>$null
  if($LASTEXITCODE -eq 0){ Write-Output ("$name :: already contains remote tip"); continue }
  $mt = @(git -C $r merge-tree --write-tree $ref HEAD 2>&1)
  if($LASTEXITCODE -ne 0){ Write-Output ("$name :: MERGE CONFLICT - skipping"); $mt | Select-Object -First 3 | ForEach-Object { Write-Output ('    ' + $_.ToString().Trim()) }; continue }
  $mout=@(git -C $r merge $ref -m ("closeout 2026-12-10: merge " + $rem + "/" + $branch) 2>&1)
  if($LASTEXITCODE -ne 0){ Write-Output ("$name :: MERGE FAILED"); $mout | Select-Object -Last 3 | ForEach-Object { Write-Output ('    ' + $_.ToString().Trim()) }; continue }
  Write-Output ("$name :: merged")
}