
$ErrorActionPreference='Continue'
$docs='C:\Users\D\Documents'
$trees=@('collider-source-Mimo','collider_flutter_ARGON_8474','The_Seer_GPT6','glm533flash-collider-files',
'collider_flutter__CLAUDE_live-models-consensus_20260927','mavis-collider-6420','glm533flash-collider',
'collider_crouton_alpha','mavis-collider-pane','collider_flutter_CLAUDE_20261020','collider_flutter_ARGON_6420',
'collider_unified_7423','The_Seer','collider_flutter_OCT25_HIGHLIGHT_41923','collider_flutter_CLAUDE ARGON',
'collider_flutter_ARGON_8474_CROUTON_ALPHA','Bunny',
'collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023','collider_flutter__COS_release_20260929',
'collider_commandcode','collider-source_v9_2_0','Aletheia','collider_flutter_premium_theme_market',
'collider_flutter_FLASH_5180','Collider Flutter - Vision OS Unified Build - WORKING COPY - from collider_flutter_premium_theme_market (Sept 23) - started 2026-09-24')
$rows=foreach($t in $trees){
  $d=Join-Path $docs $t
  $m=Join-Path $d 'lib\main.dart'
  $src=if(Test-Path $m){Get-Content $m -Raw}else{''}
  $imports=@()
  foreach($pat in @("package:material_ui/material_ui.dart","package:flutter/material.dart","core/vision/vision_kit.dart","package:cupertino_ui/cupertino_ui.dart","package:flutter/cupertino.dart","package:flutter_localizations/flutter_localizations.dart")){
    if($src -match [regex]::Escape($pat)){ $imports += $pat }
  }
  $ma=([regex]::Matches($src,'MaterialApp\(')).Count
  $sg=([regex]::Matches($src,'SmartGenScreen\(')).Count
  $prov=([regex]::Matches($src,'ChangeNotifierProvider<SmartGenStore>')).Count
  $sgimport=($src -match "features/smartgen/screens/smartgen_screen.dart")
  $gitignore=if(Test-Path (Join-Path $d '.gitignore')){Get-Content (Join-Path $d '.gitignore') -Raw}else{''}
  $allow=($gitignore -match '(?m)^/\*\s*$')
  $ao=Join-Path $d 'analysis_options.yaml'
  $aos=if(Test-Path $ao){Get-Content $ao -Raw}else{''}
  [pscustomobject]@{
    tree=$t
    imports=($imports -join '|')
    materialApp=$ma
    smartgenCalls=$sg
    storeProvider=$prov
    sgImport=$sgimport
    allowList=$allow
    hasExclude=($aos -match 'third_party')
    flutterLints=((Get-Content (Join-Path $d 'pubspec.yaml') -Raw) -match 'flutter_lints')
    splitView=(Test-Path (Join-Path $d 'lib\features\split_view\screens\synced_split_control_room.dart'))
  }
}
$rows | ConvertTo-Json -Depth 3
