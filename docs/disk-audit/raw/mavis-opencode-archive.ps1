$ErrorActionPreference='Continue'
$log='C:\Users\D\mavis-outlier\docs\disk-audit\raw\archive-log.txt'
function L($m){ ((Get-Date -Format 'HH:mm:ss') + '  ' + $m) | Out-File $log -Append -Encoding UTF8 }
$src='C:\Users\D\.local\share\opencode'
$p1='P:\My Drive\mavis-opencode-backup-2026-12-10-worktrees.tar.gz'
$p2='P:\My Drive\mavis-opencode-backup-2026-12-10-state.tar.gz'
L ('START free=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
$sw=[Diagnostics.Stopwatch]::StartNew()
tar -czf $p1 --exclude 'node_modules' --exclude '*/node_modules' --exclude '.dart_tool' --exclude '*/.dart_tool' --exclude 'build' --exclude '*/build' --exclude '.venv' --exclude '*/.venv' -C $src worktree 2>&1 | ForEach-Object { L ('tar1: ' + $_) }
L ('part1 exit=' + $LASTEXITCODE + ' sec=' + [math]::Round($sw.Elapsed.TotalSeconds,1) + ' MB=' + [math]::Round((Get-Item $p1).Length/1MB,1) + ' Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
$sw=[Diagnostics.Stopwatch]::StartNew()
tar -czf $p2 -C $src snapshot opencode.db opencode.db-wal opencode.db-shm log shell storage repos tool-output Temp auth.json mcp-auth.json 'auth.json.backup-20260926-022303-before-go-key' 'auth.json.backup-20260927-051708-before-oc-key' auth.json.openchamber.backup 2>&1 | ForEach-Object { L ('tar2: ' + $_) }
L ('part2 exit=' + $LASTEXITCODE + ' sec=' + [math]::Round($sw.Elapsed.TotalSeconds,1) + ' MB=' + [math]::Round((Get-Item $p2).Length/1MB,1) + ' Cfree=' + [math]::Round((Get-PSDrive C).Free/1GB,3))
L 'ARCHIVE_DONE'
