$ErrorActionPreference='Continue'
$root='C:\Users\D\mavis-outlier'
$scope = Get-Content "$root\tools\mavis-scope.json" -Raw | ConvertFrom-Json
$out = New-Object System.Collections.ArrayList
foreach($r in $scope){
  $repo = $r.path
  if(-not (Test-Path -LiteralPath $repo)){ [void]$out.Add([pscustomobject]@{repo=$repo; branch=''; state='repo-missing'; detail=''}); continue }
  $gd = (& git -C $repo rev-parse --path-format=absolute --git-common-dir 2>$null | Select-Object -First 1)
  $isWt = ($gd -and ($gd.Trim() -ne ($repo + '\.git')))
  $remotes = @(& git -C $repo remote 2>$null)
  $remoteRefs = @{}
  foreach($rem in $remotes){
    $url = (& git -C $repo remote get-url $rem 2>$null | Select-Object -First 1)
    $refs = @(& git -C $repo ls-remote $rem 2>$null)
    foreach($line in $refs){
      $parts = $line -split '\s+'
      if($parts.Count -ge 2){ $remoteRefs[$parts[1]] = $parts[0] }
    }
    [void]$out.Add([pscustomobject]@{repo=$repo; branch="<remote:$rem>"; state='remote-url'; detail=$url})
  }
  $branches = @(& git -C $repo for-each-ref --format='%(refname:short)|%(objectname)|%(upstream:short)' refs/heads 2>$null)
  foreach($b in $branches){
    $pp = $b -split '\|'
    $bn = $pp[0]; $sha = $pp[1]; $up = $pp[2]
    $state='ok'; $detail=''
    if($up){
      $rem = ($up -split '/')[0]; $rb = $up -replace ([regex]::Escape($rem)+'/'),''
      $rref = 'refs/heads/' + $rb
      if($remoteRefs.ContainsKey($rref)){
        if($remoteRefs[$rref] -eq $sha){ $state='pushed-in-sync' }
        else{
          $anc = (& git -C $repo merge-base --is-ancestor $sha $rref 2>$null)
          if($LASTEXITCODE -eq 0){ $state='pushed-remote-ahead' }
          else { $state='local-ahead-remote' }
        }
      } else { $state='not-on-remote' }
    } else {
      $found = $false
      foreach($k in $remoteRefs.Keys){ if($k -eq ('refs/heads/' + $bn)){ $found=$true } }
      if($found){ $state='local-branch-exists-on-remote' } else { $state='no-upstream' }
    }
    [void]$out.Add([pscustomobject]@{repo=$repo; branch=$bn; state=$state; detail=$up})
  }
}
$out | ConvertTo-Json -Depth 4 | Set-Content "$root\tools\mavis-audit-state.json" -Encoding UTF8
Write-Output ('rows=' + $out.Count)
$out | Group-Object state | ForEach-Object { Write-Output ($_.Name + ' = ' + $_.Count) }