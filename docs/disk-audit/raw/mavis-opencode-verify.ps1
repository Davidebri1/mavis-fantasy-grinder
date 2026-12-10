$ErrorActionPreference='Continue'
$out='C:\Users\D\mavis-outlier\docs\disk-audit\raw'
$src='C:\Users\D\.local\share\opencode'
$log="$out\verify-log.txt"
function L($m){ ((Get-Date -Format 'HH:mm:ss') + '  ' + $m) | Out-File $log -Append -Encoding UTF8 }

$waited=0
while($waited -lt 1800){
  $t = Get-Content "$out\archive-log.txt" -Raw -ErrorAction SilentlyContinue
  if($t -match 'CHUNK8_DONE'){ break }
  Start-Sleep -Seconds 6; $waited += 6
}
L ('verify: waited ' + $waited + 's for chunks')

$regen = @('node_modules','.dart_tool','build','.venv')
$corrupt = '753e52450e8e319bf7a341ce6119237e8efbc7'
$specs = @(
 @{id='01'; file='mavis-opencode-backup-2026-12-10-01-worktree-gauntlet-221c160e.tar.gz'; roots=@('worktree\221c160e7278031e2c84b6fd6044b73153b3f471'); excl=$regen; dropCorrupt=$false},
 @{id='02'; file='mavis-opencode-backup-2026-12-10-02-worktree-7096effd.tar.gz'; roots=@('worktree\7096effdddea9fada5d3cca9be6b6e84fbe49327'); excl=$regen; dropCorrupt=$false},
 @{id='03'; file='mavis-opencode-backup-2026-12-10-03-worktree-c105e5fa.tar.gz'; roots=@('worktree\c105e5fa0c05ccd77deee8aee0db82f35cd05998'); excl=$regen; dropCorrupt=$false},
 @{id='04'; file='mavis-opencode-backup-2026-12-10-04-snapshot-b0452c62.tar.gz'; roots=@('snapshot\b0452c62c1ed3d730ad25c83450d09c6914353c7'); excl=@(); dropCorrupt=$false},
 @{id='05'; file='mavis-opencode-backup-2026-12-10-05-snapshot-221c160e.tar.gz'; roots=@('snapshot\221c160e7278031e2c84b6fd6044b73153b3f471'); excl=@(); dropCorrupt=$false},
 @{id='06'; file='mavis-opencode-backup-2026-12-10-06-snapshot-rest.tar.gz'; roots=@('snapshot\be3c20c8270de9b25fd63159fc89a0dd74af033e','snapshot\7096effdddea9fada5d3cca9be6b6e84fbe49327','snapshot\global','snapshot\85fbd8c4e9ae6df7e3c54ec7c138580fd91c50ac','snapshot\3c10fe485eddcbed7b25c5bed2504b575859feda'); excl=@(); dropCorrupt=$false},
 @{id='07'; file='mavis-opencode-backup-2026-12-10-07-db-and-logs.tar.gz'; roots=@('opencode.db','opencode.db-wal','opencode.db-shm','log','shell','storage','repos','tool-output','Temp','auth.json','mcp-auth.json','auth.json.backup-20260926-022303-before-go-key','auth.json.backup-20260927-051708-before-oc-key','auth.json.openchamber.backup'); excl=@(); dropCorrupt=$false},
 @{id='08'; file='mavis-opencode-backup-2026-12-10-08-worktree-85fbd8c4.tar.gz'; roots=@('worktree\85fbd8c4e9ae6df7e3c54ec7c138580fd91c50ac'); excl=$regen; dropCorrupt=$true}
)

L 'measuring expected source inventory'
$all = @(Get-ChildItem -LiteralPath $src -Recurse -File -Force -ErrorAction SilentlyContinue)
$exp=@{}
foreach($s in $specs){ $exp[$s.id] = @{files=0; bytes=[int64]0} }
foreach($f in $all){
  $rel = $f.FullName.Substring($src.Length+1)
  foreach($s in $specs){
    $hit=$false
    foreach($root in $s.roots){
      if($rel -eq $root){ $hit=$true; break }
      if($rel.StartsWith($root + '\')){ $hit=$true; break }
    }
    if(-not $hit){ continue }
    $parts = $rel -split '\\'
    $skip=$false
    foreach($p in $parts){ if($s.excl -contains $p){ $skip=$true; break } }
    if($skip){ break }
    if($s.dropCorrupt -and $f.Name -eq $corrupt){ break }
    $exp[$s.id].files++; $exp[$s.id].bytes += $f.Length
    break
  }
}

$res=@()
foreach($s in $specs){
  $drive = Join-Path 'P:\My Drive' $s.file
  if(-not (Test-Path $drive)){ L ($s.id + ' MISSING on Drive: ' + $drive); $res += @{id=$s.id; file=$drive; present=$false}; continue }
  $sw=[Diagnostics.Stopwatch]::StartNew()
  $listing = tar -tzvf $drive 2>&1
  $code=$LASTEXITCODE
  $entries=0; $bytes=[int64]0
  foreach($line in $listing){ if($line -match '^-' -and $line -match '\s(\d+)\s+\S+\s*$'){ $entries++; $bytes += [int64]$Matches[1] } }
  $errs = @($listing | Where-Object { $_ -match 'tar: ' } | Select-Object -First 5)
  $ok = ($code -eq 0) -and ($entries -eq $exp[$s.id].files) -and ($bytes -eq $exp[$s.id].bytes)
  L ($s.id + ' tar_exit=' + $code + ' entries=' + $entries + ' (expected ' + $exp[$s.id].files + ') bytes=' + $bytes + ' (expected ' + $exp[$s.id].bytes + ') match=' + $ok + ' sec=' + [math]::Round($sw.Elapsed.TotalSeconds,1))
  if($errs.Count -gt 0){ L ('   errors: ' + ($errs -join ' | ')) }
  $res += @{id=$s.id; file=$drive; present=$true; drive_bytes=(Get-Item $drive).Length; tar_exit=$code; entries=$entries; expected_entries=$exp[$s.id].files; uncompressed_bytes=$bytes; expected_bytes=$exp[$s.id].bytes; match=$ok; errors=$errs}
}
$allmatch = (@($res | Where-Object { -not $_.match }).Count -eq 0)
L ('ALL CHUNKS MATCH = ' + $allmatch)
@{ verified_at=(Get-Date).ToString('s'); all_match=$allmatch; chunks=$res } | ConvertTo-Json -Depth 6 | Out-File "$out\opencode-upload-verification.json" -Encoding UTF8
L 'VERIFY_DONE'
