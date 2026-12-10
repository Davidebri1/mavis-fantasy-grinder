
$ErrorActionPreference='Continue'
function Section([string]$t){ Write-Output ("=== " + $t + " ===") }

Section "mavis-outlier untracked: top-level breakdown"
$un = @(& git -C 'C:\Users\D\mavis-outlier' ls-files --others --exclude-standard 2>$null)
$groups = @{}
foreach($u in $un){
  $top = ($u -split '/')[0]
  if(-not $groups.ContainsKey($top)){ $groups[$top]=@(0,0) }
}
# measure per top dir
$dirs = @{}
foreach($u in $un){
  $parts = $u -split '/'
  $key = if($parts.Count -ge 2){ $parts[0] + '/' + $parts[1] } else { $parts[0] }
  if(-not $dirs.ContainsKey($key)){ $dirs[$key]=[int64]0 }
  $f = Join-Path 'C:\Users\D\mavis-outlier' $u
  try { if([System.IO.File]::Exists($f)){ $dirs[$key] += (New-Object System.IO.FileInfo($f)).Length } } catch {}
}
foreach($k in ($dirs.Keys | Sort-Object { -$dirs[$_] } | Select-Object -First 15)){
  Write-Output ("  " + $k + " = " + [math]::Round($dirs[$k]/1MB,2) + " MB")
}

Section "mavis-outlier frontend/react deletions (3 files) - referenced elsewhere?"
foreach($f in @('frontend/react/scripts/mavis-verify-disclosure.mjs','frontend/react/src/assets/dk-showdown-jax-bal.json','frontend/react/src/lib/mavis-sample.ts')){
  Write-Output ("-- " + $f)
  & git -C 'C:\Users\D\mavis-outlier' grep -l -F -- $f 2>$null | Select-Object -First 6
}

Section "ARGON_8474_CROUTON_ALPHA deletion list (155)"
& git -C 'C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA' diff --name-only --diff-filter=D | Select-Object -First 60

Section "gauntlet untracked breakdown"
$un2 = @(& git -C 'C:\Users\D\Documents\gauntlet' ls-files --others --exclude-standard 2>$null)
$dirs2=@{}
foreach($u in $un2){ $parts=$u -split '/'; $key = if($parts.Count -ge 2){ $parts[0]+'/'+$parts[1] } else { $parts[0] }; if(-not $dirs2.ContainsKey($key)){$dirs2[$key]=[int64]0}; $f=Join-Path 'C:\Users\D\Documents\gauntlet' $u; try{ if([System.IO.File]::Exists($f)){$dirs2[$key]+=(New-Object System.IO.FileInfo($f)).Length} }catch{} }
foreach($k in ($dirs2.Keys | Sort-Object { -$dirs2[$_] } | Select-Object -First 8)){ Write-Output ("  " + $k + " = " + [math]::Round($dirs2[$k]/1MB,2) + " MB") }

Section "collider_flutter_CLAUDE ARGON untracked breakdown (582MB)"
$un3 = @(& git -C 'C:\Users\D\Documents\collider_flutter_CLAUDE ARGON' ls-files --others --exclude-standard 2>$null)
$dirs3=@{}
foreach($u in $un3){ $parts=$u -split '/'; $key = if($parts.Count -ge 2){ $parts[0]+'/'+$parts[1] } else { $parts[0] }; if(-not $dirs3.ContainsKey($key)){$dirs3[$key]=[int64]0}; $f=Join-Path 'C:\Users\D\Documents\collider_flutter_CLAUDE ARGON' $u; try{ if([System.IO.File]::Exists($f)){$dirs3[$key]+=(New-Object System.IO.FileInfo($f)).Length} }catch{} }
foreach($k in ($dirs3.Keys | Sort-Object { -$dirs3[$_] } | Select-Object -First 8)){ Write-Output ("  " + $k + " = " + [math]::Round($dirs3[$k]/1MB,2) + " MB") }

Section "gtoons untracked breakdown (287MB)"
$un4 = @(& git -C 'C:\Users\D\Documents\gtoons' ls-files --others --exclude-standard 2>$null)
$dirs4=@{}
foreach($u in $un4){ $parts=$u -split '/'; $key = if($parts.Count -ge 2){ $parts[0]+'/'+$parts[1] } else { $parts[0] }; if(-not $dirs4.ContainsKey($key)){$dirs4[$key]=[int64]0}; $f=Join-Path 'C:\Users\D\Documents\gtoons' $u; try{ if([System.IO.File]::Exists($f)){$dirs4[$key]+=(New-Object System.IO.FileInfo($f)).Length} }catch{} }
foreach($k in ($dirs4.Keys | Sort-Object { -$dirs4[$_] } | Select-Object -First 8)){ Write-Output ("  " + $k + " = " + [math]::Round($dirs4[$k]/1MB,2) + " MB") }
