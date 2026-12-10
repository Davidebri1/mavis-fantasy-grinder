$ErrorActionPreference='SilentlyContinue'
$cut=[datetime]'2026-10-15'
$dump = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-git-dump.json' -Raw | ConvertFrom-Json
$out=@()
foreach($r in $dump){
  $p=$r.path
  if(-not (Test-Path $p)){ continue }
  $gd=(& git -C $p rev-parse --path-format=absolute --absolute-git-dir 2>$null); if(-not $gd){continue}
  $common=(& git -C $p rev-parse --path-format=absolute --git-common-dir 2>$null); if(-not $common){$common=$gd}
  $isWt=($common -ne $gd)
  # --- branches (all) with dates ---
  $brs=@()
  foreach($b in (& git -C $p for-each-ref --format='%(refname:short)|%(committerdate:short)|%(upstream:short)|%(upstream:remotename)' refs/heads 2>$null)){
    if(-not $b){continue}
    $x=$b -split '\|'
    $brs += [pscustomobject]@{name=$x[0]; date=[datetime]$x[1]; sha=(& git -C $p rev-parse --short $x[0] 2>$null); upstream=$x[2]; upstreamRemote=$x[3]}
  }
  # --- dirty files: newest mtime ---
  $newest=$null; $dirtyPaths=@()
  foreach($s in (& git -C $p status --porcelain 2>$null)){
    if(-not $s){continue}
    $rel=$s.Substring(3).Trim(); if($rel -like '* -> *'){$rel=($rel -split ' -> ')[-1]}
    $dirtyPaths += $rel
    $f=Join-Path $p $rel
    if(Test-Path -LiteralPath $f){ $it=Get-Item -LiteralPath $f -Force
      if($it.PSIsContainer){ $c=Get-ChildItem $f -Recurse -File -Force -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1; if($c -and (!$newest -or $c.LastWriteTime -gt $newest)){$newest=$c.LastWriteTime} }
      else { if($it.LastWriteTime -gt $newest){$newest=$it.LastWriteTime} } }
  }
  # --- stashes ---
  $st=@()
  foreach($s in (& git -C $p stash list --format='%gd|%ci|%s' 2>$null)){ if($s){ $x=$s -split '\|',3; $st += [pscustomobject]@{ref=$x[0]; date=[datetime]$x[1]; msg=$x[2]} } }
  # --- in-window branches ---
  $inw=@($brs | Where-Object { $_.date -ge $cut })
  $dirtyIn = ($newest -and $newest -ge $cut)
  $stashIn = @($st | Where-Object { $_.date -ge $cut })
  if($inw.Count -eq 0 -and -not $dirtyIn -and $stashIn.Count -eq 0){ continue }
  $remotes=@(& git -C $p remote 2>$null)
  $out += [pscustomobject]@{ path=$p; isWorktree=$isWt; remotes=$remotes; newestDirty=$newest; dirtyInWindow=$dirtyIn; dirtyPaths=$dirtyPaths; branches=$brs; inWindowBranches=$inw; stashes=$st; stashesInWindow=$stashIn }
}
$out | ConvertTo-Json -Depth 6 | Out-File 'C:\Users\D\mavis-outlier\tools\mavis-scope.json' -Encoding utf8
Write-Output ('SCOPE REPOS = ' + $out.Count)
foreach($o in $out){ Write-Output ('  ' + $o.path + ' | inWinBranches=' + $o.inWindowBranches.Count + ' | dirtyInWin=' + $o.dirtyInWindow + ' | stashInWin=' + $o.stashesInWindow.Count + ' | remotes=' + ($o.remotes -join ',')) }