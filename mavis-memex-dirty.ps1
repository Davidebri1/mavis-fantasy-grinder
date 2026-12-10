
$ErrorActionPreference='Continue'
$docs='C:\Users\D\Documents'
$trees=@('collider-source-Mimo','collider_flutter_ARGON_8474','The_Seer_GPT6','glm533flash-collider-files',
'collider_flutter__CLAUDE_live-models-consensus_20260927','mavis-collider-6420','glm533flash-collider',
'collider_crouton_alpha','mavis-collider-pane','collider_flutter_CLAUDE_20261020','collider_flutter_ARGON_6420',
'collider_unified_7423','The_Seer','collider_flutter_OCT25_HIGHLIGHT_41923','collider_flutter_CLAUDE ARGON',
'collider_flutter_ARGON_8474_CROUTON_ALPHA','Bunny',
'collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023','collider_flutter__COS_release_20260929',
'collider_commandcode','collider-source_v9_2_0')
$rows=foreach($t in $trees){
  $d=Join-Path $docs $t
  $dirty=@(git -C $d status --porcelain 2>$null)
  $crit=@($dirty | Where-Object { $_ -match 'lib/main\.dart|pubspec\.(yaml|lock)|analysis_options|\.gitignore' })
  [pscustomobject]@{
    tree=$t
    n=$dirty.Count
    critical=($crit -join ' ; ')
    untracked=(@($dirty | Where-Object { $_ -match '^\?\?' }).Count)
  }
}
$rows | ConvertTo-Json -Depth 3
