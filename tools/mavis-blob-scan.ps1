$ErrorActionPreference='SilentlyContinue'
$path = 'third_party/memex/lib/data/services/gemini_auth_service.dart'
function RemoteBlobs($repo,$label) {
  Write-Output ("===== " + $label + " =====")
  git -C $repo for-each-ref --format='%(refname:short)' refs/remotes 2>$null | ForEach-Object {
    $b = $_
    $blob = git -C $repo ls-tree $b -- $path 2>$null
    if ($blob) {
      $parts = $blob -split '\s+'
      $sha = $parts[2]
      $kind = 'MISSING'
      if ($sha -eq '82de620bda385a89a19d9795feb6421a6bbeb0af') { $kind = 'GARBAGE(decimal)' }
      elseif ($sha -eq 'a779ee77dab35bb80eb6e2413727d12420def01e') { $kind = 'GOOD(upstream+secret-via-define)' }
      else { $kind = 'other:' + $sha.Substring(0,8) }
      Write-Output ("  " + $b + " -> " + $kind)
    }
  }
}
RemoteBlobs 'C:\Users\D\Documents\collider-source-Mimo' 'mimo'
RemoteBlobs 'C:\Users\D\Documents\collider_flutter_ARGON_8474' 'argon8474'
RemoteBlobs 'C:\Users\D\Documents\collider_flutter_ARGON_6420' 'argon6420'
Write-Output '===== mimo: which remote branches contain 3216630 ====='
git -C 'C:\Users\D\Documents\collider-source-Mimo' branch -r --contains 3216630
Write-Output '===== mimo: local branches with garbage blob ====='
git -C 'C:\Users\D\Documents\collider-source-Mimo' for-each-ref --format='%(refname:short)' refs/heads | ForEach-Object {
  $blob = git -C 'C:\Users\D\Documents\collider-source-Mimo' ls-tree $_ -- $path 2>$null
  if ($blob -match '82de620bda385a89a19d9795feb6421a6bbeb0af') { Write-Output ("  " + $_ + " -> GARBAGE") }
}
