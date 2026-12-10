$ErrorActionPreference='Continue'
$log='C:\Users\D\mavis-outlier\docs\disk-audit\raw\archive-log.txt'
function L($m){ ((Get-Date -Format 'HH:mm:ss') + '  ' + $m) | Out-File $log -Append -Encoding UTF8 }
$src='C:\Users\D\.local\share\opencode'
$drive='P:\My Drive'
$ex=@('--exclude','node_modules','--exclude','*/node_modules','--exclude','.dart_tool','--exclude','*/.dart_tool','--exclude','build','--exclude','*/build','--exclude','.venv','--exclude','*/.venv')
$chunks = @(
  @{n='01-worktree-gauntlet-221c160e'; args=@('worktree\221c160e7278031e2c84b6fd6044b73153b3f471'); useEx=$true},
  @{n='02-worktree-7096effd'; args=@('worktree\7096effdddea9fada5d3cca9be6b6e84fbe49327'); useEx=$true},
  @{n='03-worktree-c105e5fa'; args=@('worktree\c105e5fa0c05ccd77deee8aee0db82f35cd05998'); useEx=$true},
  @{n='04-snapshot-b0452c62'; args=@('snapshot\b0452c62c1ed3d730ad25c83450d09c6914353c7'); useEx=$false},
  @{n='05-snapshot-221c160e'; args=@('snapshot\221c160e7278031e2c84b6fd6044b73153b3f471'); useEx=$false},
  @{n='06-snapshot-rest'; args=@('snapshot\be3c20c8270de9b25fd63159fc89a0dd74af033e','snapshot\7096effdddea9fada5d3cca9be6b6e84fbe49327','snapshot\global','snapshot\85fbd8c4e9ae6df7e3c54ec7c138580fd91c50ac','snapshot\3c10fe485eddcbed7b25c5bed2504b575859feda'); useEx=$false},
  @{n='07-db-and-logs'; args=@('opencode.db','opencode.db-wal','opencode.db-shm','log','shell','storage','repos','tool-output','Temp','auth.json','mcp-auth.json','auth.json.backup-20260926-022303-before-go-key','auth.json.backup-20260927-051708-before-oc-key','auth.json.openchamber.backup'); useEx=$false},
  @{n='08-worktree-85fbd8c4-bigobject'; args=@('worktree\85fbd8c4e9ae6df7e3c54ec7c138580fd91c50ac'); useEx=$true}
)
L ('CHUNKED START free=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
foreach($c in $chunks){
  $out = Join-Path $drive ('mavis-opencode-backup-2026-12-10-' + $c.n + '.tar.gz')
  $sw=[Diagnostics.Stopwatch]::StartNew()
  $args = @('-czf',$out)
  if($c.useEx){ $args += $ex }
  $args += @('-C',$src) + $c.args
  & tar @args 2>&1 | ForEach-Object { L ('tar: ' + $_) }
  $mb = [math]::Round((Get-Item $out).Length/1MB,1)
  L ($c.n + ' exit=' + $LASTEXITCODE + ' MB=' + $mb + ' sec=' + [math]::Round($sw.Elapsed.TotalSeconds,1) + ' Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
  Start-Sleep -Seconds 10
  L ('   after 10s settle Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
}
L 'CHUNKED_DONE'
