$ErrorActionPreference='SilentlyContinue'
Write-Output '### index path sharing'
$pairs = @(
 @('C:/Users/D/Documents/collider_flutter_OCT25_HIGHLIGHT_41923','C:/Users/D/Documents/collider_source_builds/flash41923'),
 @('C:/Users/D/Documents/glm533flash-collider-files','C:/Users/D/.local/share/opencode/worktree/c105e5fa0c05ccd77deee8aee0db82f35cd05998/glm533flash-closeout'),
 @('C:/Users/D/Documents/.mavis-review/source-main','C:/Users/D/Documents/collider-source-Mimo/.worktrees/premium-market-phone')
)
foreach ($pair in $pairs) {
  foreach ($d in $pair) {
    $ip = (git -C $d rev-parse --git-path index)
    $gd = (git -C $d rev-parse --absolute-git-dir)
    $hd = (git -C $d rev-parse HEAD)
    Write-Output ('  ' + $d)
    Write-Output ('     gitdir=' + $gd)
    Write-Output ('     index=' + $ip)
    Write-Output ('     HEAD=' + $hd)
  }
  Write-Output ('  ---')
}
Write-Output '### PUSH AUTH (dry run, capture all)'
$out = & git -C 'C:/Users/D/Documents/collider-source-Mimo' push --dry-run origin 'HEAD:refs/heads/sweep-auth-probe-2026-12-10' 2>&1
Write-Output ('exitCode=' + $LASTEXITCODE)
$out | ForEach-Object { Write-Output ('  ' + $_) }
Write-Output '### CRLF check on artifacts/mavis-collider-6420'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474/artifacts/mavis-collider-6420' diff --stat --ignore-cr-at-eol -- lib/main.dart lib/core/vision/vision_kit.dart
Write-Output '### sample of that diff'
git -C 'C:/Users/D/Documents/collider_flutter_ARGON_8474/artifacts/mavis-collider-6420' diff -- lib/models/theme_def.dart | Select-Object -First 40
Write-Output '### disk free'
Get-PSDrive C | Select-Object Used,Free | ForEach-Object { Write-Output ('  used=' + [math]::Round($_.Used/1GB,1) + 'GB free=' + [math]::Round($_.Free/1GB,1) + 'GB') }
