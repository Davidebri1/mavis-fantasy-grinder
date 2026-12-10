
$ErrorActionPreference='Continue'
$docs='C:\Users\D\Documents'
$trees=@('collider-source-Mimo','collider_flutter_ARGON_8474','The_Seer_GPT6','glm533flash-collider-files',
'collider_flutter__CLAUDE_live-models-consensus_20260927','mavis-collider-6420','glm533flash-collider',
'collider_crouton_alpha','mavis-collider-pane','collider_flutter_CLAUDE_20261020','collider_flutter_ARGON_6420',
'collider_unified_7423','The_Seer','collider_flutter_OCT25_HIGHLIGHT_41923','collider_flutter_CLAUDE ARGON',
'collider_flutter_ARGON_8474_CROUTON_ALPHA','Collider_row21','Bunny',
'collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023','collider_flutter__COS_release_20260929',
'collider_commandcode','collider-source_v9_2_0')
$rows=foreach($t in $trees){
  $d=Join-Path $docs $t
  $gitok=$false; $urls=@(); $head=$false; $branch=''
  git -C $d rev-parse --git-dir *> $null
  if($LASTEXITCODE -eq 0){
    $gitok=$true
    git -C $d rev-parse --verify HEAD *> $null
    if($LASTEXITCODE -eq 0){$head=$true}
    $branch=(git -C $d symbolic-ref --short HEAD 2>$null | Out-String).Trim()
    foreach($r in (git -C $d remote 2>$null)){
      $u=(git -C $d remote get-url $r 2>$null | Out-String).Trim()
      $urls += "$r=$u"
    }
  }
  [pscustomobject]@{ tree=$t; git=$gitok; head=$head; branch=$branch; urls=($urls -join ' | ') }
}
$rows | ConvertTo-Json -Depth 3
