$ErrorActionPreference = 'Continue'
$src = 'C:\Users\D\Documents\collider_flutter_OCT25_HIGHLIGHT_41923'
$dst = 'C:\Users\D\Documents\collider_source_builds\flash41923'
$paths = @('docs/HIG_prd55.csv','docs/HIG_rubric.json','docs/QA_mavis-collider-consensus-defect-2026-11-22.md','docs/QA_mavis-collider-front-runner-testcard-2026-11-22.md','docs/QA_mavis-hig-action-items-2026-11-17.md','docs/QA_mavis-hig-worktree-review-2026-11-12.md','docs/hig_audit.json','docs/shots','docs/source_inventory.json')
foreach ($rel in $paths) {
  $s = Join-Path $src $rel
  $d = Join-Path $dst $rel
  if (-not (Test-Path -LiteralPath $s)) { Write-Output ('MISS-SRC ' + $rel); continue }
  if (Test-Path -LiteralPath $d) { Write-Output ('SKIP-EXISTS ' + $rel); continue }
  $parent = Split-Path $d -Parent
  if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
  Copy-Item -LiteralPath $s -Destination $d -Recurse -Force
  Write-Output ('COPIED ' + $rel)
}