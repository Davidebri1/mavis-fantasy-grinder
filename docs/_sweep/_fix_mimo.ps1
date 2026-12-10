$ErrorActionPreference = 'Continue'
$r = 'C:\Users\D\Documents\collider-source-Mimo'
$gi = Join-Path $r '.gitignore'
if (-not (Test-Path -LiteralPath $gi)) { Write-Output 'NO-GITIGNORE' }
else {
  $c = Get-Content -LiteralPath $gi -Raw -Encoding UTF8
  if ($c -notmatch '(?m)^\.worktrees/') {
    Add-Content -LiteralPath $gi -Value "`n# Local worktree checkouts are not part of the repository`n.worktrees/" -Encoding UTF8
    Write-Output 'GITIGNORE-UPDATED'
  } else { Write-Output 'GITIGNORE-ALREADY' }
}
$o = git -C $r rm --cached -- '.worktrees/live-wallpaper-resume' '.worktrees/premium-market-phone' 2>&1
Write-Output ('RM-CACHED exit=' + $LASTEXITCODE)
$o | ForEach-Object { Write-Output ('   ' + $_) }
$co = git -C $r commit -m 'chore: stop tracking the local .worktrees pointer files' -m 'The worktree pointer files were committed by mistake. They are ignored now and removed from the index; the files stay on disk.' 2>&1
Write-Output ('COMMIT exit=' + $LASTEXITCODE)
$co | ForEach-Object { Write-Output ('   ' + $_) }
Write-Output '--- status after ---'
git -C $r status --short
git -C $r log --oneline -2