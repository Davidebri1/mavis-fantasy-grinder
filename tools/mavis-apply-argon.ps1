$ErrorActionPreference='Stop'
$m='C:\Users\D\Documents\collider_flutter_ARGON_8474'
$map=Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-argon-map.json' -Raw | ConvertFrom-Json
$old = @{
 'session-52917-opus'='f46e64dc8bb7fca941e4869c13913eddfd31a316';
 'session-37418-rollback-backup'='406fec20bc870ca1cf84393a4123db410ce87382';
 'feature/ambient-chat-card'='a0a8a71a19f5e3f91682d326263f3e20cac51b31';
 'review/oct25-41923-snapshot-2026-12-03'='b091be6890301756dc5a807d245e3ec274f42c14';
 'glm8474-fixes'='ccfb2478ede3ed8e55f07f82ae828deabbeb3847'
}
foreach($b in $old.Keys){
  $safe = ($b -replace '[^A-Za-z0-9]','-')
  & git -C $m branch ("closeout/20261210-pre-secret-scrub-" + $safe) $old[$b]
}
Write-Output 'preservation branches created'
foreach($b in $old.Keys){
  $new = $map.$b
  & git -C $m update-ref ("refs/heads/" + $b) $new $old[$b]
  Write-Output ("ref {0} -> {1} exit={2}" -f $b, $new.Substring(0,8), $LASTEXITCODE)
}
Write-Output '--- pushing ---'
foreach($b in $old.Keys){
  $out = @(& git -C $m push origin ("refs/heads/" + $b + ":refs/heads/" + $b) 2>&1)
  Write-Output ("[{0}] {1} :: {2}" -f $(if($LASTEXITCODE -eq 0){'OK '}else{'ERR'}), $b, (($out | Select-Object -Last 2) -join ' ~ '))
}