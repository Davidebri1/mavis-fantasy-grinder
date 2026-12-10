param(
  [Parameter(Mandatory=$true)][string]$PlanFile,
  [Parameter(Mandatory=$true)][string]$LogFile
)
$ErrorActionPreference = 'Continue'
$plan = Get-Content $PlanFile -Raw -Encoding UTF8 | ConvertFrom-Json
$log = New-Object System.Collections.Generic.List[string]
foreach ($step in $plan) {
  $repo = $step.repo
  $action = $step.action
  if ($action -eq 'commit') {
    $stage = $step.stage
    if ($stage -ne 'none') {
      $paths = @()
      foreach ($f in $step.files) { $paths += $f }
      if ($stage -eq 'add') {
        $keep = @()
        foreach ($f in $paths) { if (Test-Path -LiteralPath (Join-Path $repo $f)) { $keep += $f } else { $log.Add("SKIP-MISSING|$repo|$f") } }
        $paths = $keep
      }
      if ($paths.Count -eq 0) { $log.Add("STAGE-EMPTY|$repo") }
      else {
        if ($stage -eq 'add') { $gargs = @('-C', $repo, 'add', '--') + $paths } else { $gargs = @('-C', $repo, 'add', '-u', '--') + $paths }
        $o = & git @gargs 2>&1 | Out-String
        if ($LASTEXITCODE -ne 0) { $log.Add("ADD-FAIL|$repo|" + ($o -replace "`r?`n",' ')); continue }
      }
    }
    $cargs = @('-C', $repo, 'commit', '-m', $step.message)
    if ($step.body) { $cargs += @('-m', $step.body) }
    $co = & git @cargs 2>&1 | Out-String
    $code = $LASTEXITCODE
    if ($code -ne 0) { $log.Add("COMMIT-FAIL($code)|$repo|" + ($co -replace "`r?`n",' ')) }
    else {
      $sha = (& git -C $repo rev-parse --short HEAD | Out-String).Trim()
      $sub = (& git -C $repo log -1 --format=%s | Out-String).Trim()
      $log.Add("COMMIT-OK|$repo|$sha|$sub")
    }
  }
  elseif ($action -eq 'push') {
    $pargs = @('-C', $repo, 'push')
    if ($step.setup) { $pargs += @('-u', $step.remote, $step.branch) } else { $pargs += @($step.remote, $step.branch) }
    $po = & git @pargs 2>&1 | Out-String
    $code = $LASTEXITCODE
    $last = (($po -split "`r?`n") | Where-Object { $_.Trim() -ne '' } | Select-Object -Last 3) -join ' // '
    $log.Add("PUSH-$code|$repo|$($step.remote)/$($step.branch)|$last")
  }
  elseif ($action -eq 'branch') {
    $bo = & git -C $repo checkout -b $step.branch 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { $log.Add("BRANCH-FAIL|$repo|$($step.branch)|" + ($bo -replace "`r?`n",' ')) }
    else { $log.Add("BRANCH-OK|$repo|$($step.branch)") }
  }
  elseif ($action -eq 'merge') {
    $mo = & git -C $repo -c core.editor=true merge --no-ff $step.branch 2>&1 | Out-String
    $code = $LASTEXITCODE
    if ($code -ne 0) { $log.Add("MERGE-FAIL($code)|$repo|$($step.branch)|" + (((($mo -split "`r?`n") | Where-Object {$_.Trim() -ne ''}) | Select-Object -Last 4) -join ' // ')) }
    else {
      $sha = (& git -C $repo rev-parse --short HEAD | Out-String).Trim()
      $log.Add("MERGE-OK|$repo|$($step.branch)|$sha")
    }
  }
  elseif ($action -eq 'note') { $log.Add("NOTE|$repo|" + $step.message) }
}
$log | Set-Content -Path $LogFile -Encoding UTF8
Get-Content $LogFile -Encoding UTF8