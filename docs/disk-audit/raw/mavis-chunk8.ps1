$ErrorActionPreference='Continue'
$log='C:\Users\D\mavis-outlier\docs\disk-audit\raw\archive-log.txt'
function L($m){ ((Get-Date -Format 'HH:mm:ss') + '  ' + $m) | Out-File $log -Append -Encoding UTF8 }
$waited=0
while($waited -lt 1500){
  $t = Get-Content $log -Raw -ErrorAction SilentlyContinue
  if($t -match '07-db-and-logs exit=0'){ break }
  if($t -match 'CHUNKED_DONE'){ L 'chunk job already finished; nothing to interrupt'; break }
  Start-Sleep -Seconds 5; $waited += 5
}
L ('CHUNK8 watcher waited ' + $waited + 's')
$procs = Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*mavis-opencode-chunks.ps1*' }
foreach($p in $procs){ L ('stopping chunk job PID ' + $p.ProcessId); Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue }
Start-Sleep -Seconds 4
$src='C:\Users\D\.local\share\opencode'
$out='P:\My Drive\mavis-opencode-backup-2026-12-10-08-worktree-85fbd8c4.tar.gz'
$ex=@('--exclude','*/753e52450e8e319bf7a341ce6119237e8efbc7','--exclude','node_modules','--exclude','*/node_modules','--exclude','.dart_tool','--exclude','*/.dart_tool','--exclude','build','--exclude','*/build','--exclude','.venv','--exclude','*/.venv')
$sw=[Diagnostics.Stopwatch]::StartNew()
& tar -czf $out @ex -C $src 'worktree\85fbd8c4e9ae6df7e3c54ec7c138580fd91c50ac' 2>&1 | ForEach-Object { L ('tar8: ' + $_) }
L ('08-worktree-85fbd8c4 exit=' + $LASTEXITCODE + ' MB=' + [math]::Round((Get-Item $out).Length/1MB,1) + ' sec=' + [math]::Round($sw.Elapsed.TotalSeconds,1) + ' Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
L 'CHUNK8_DONE'
