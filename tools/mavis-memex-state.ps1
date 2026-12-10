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
$pats='sk-[A-Za-z0-9]{20,}|gsk_[A-Za-z0-9]{20,}|GOCSPX-[A-Za-z0-9_-]{10,}|[0-9]{10,}-[a-z0-9]+\.apps\.googleusercontent\.com'
foreach($r in $repos){
  $name=Split-Path $r -Leaf
  $branch=(& git -C $r rev-parse --abbrev-ref HEAD).Trim()
  $remotes=@(git -C $r remote)
  if($remotes.Count -eq 0){ Write-Output ("$name :: no remote"); continue }
  $rem=$remotes[0]
  & git -C $r fetch $rem 2>&1 | Out-Null
  $ref="refs/remotes/$rem/$branch"
  $rsha=(& git -C $r rev-parse $ref 2>$null)
  $lsha=(& git -C $r rev-parse HEAD).Trim()
  if(-not $rsha){ Write-Output ("$name :: branch not on remote yet"); continue }
  if($rsha -eq $lsha){ Write-Output ("$name :: in sync"); continue }
  & git -C $r merge-base --is-ancestor $lsha $rsha 2>$null
  $localBehind = ($LASTEXITCODE -eq 0)
  & git -C $r merge-base --is-ancestor $rsha $lsha 2>$null
  $remoteBehind = ($LASTEXITCODE -eq 0)
  $state = if($localBehind){'local-behind'} elseif($remoteBehind){'local-ahead'} else {'diverged'}
  $secretFiles=@(git -C $r grep -l -I -E $pats $lsha 2>$null)
  Write-Output ("{0} :: {1} :: secretFilesInTip={2}" -f $name,$state,$secretFiles.Count)
}