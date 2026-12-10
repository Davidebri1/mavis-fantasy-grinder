$ErrorActionPreference='SilentlyContinue'
$mimo='C:\Users\D\Documents\collider-source-Mimo'
$argon='C:\Users\D\Documents\collider_flutter_ARGON_8474'
$m = @{}
git -C $mimo ls-tree -r 3216630 -- third_party/memex | ForEach-Object {
  if ($_ -match '^[0-9]+ blob ([0-9a-f]{40})\t(.*)$') { $m[$matches[2]] = $matches[1] }
}
$a = @{}
git -C $argon ls-tree -r origin/feature/mavis-memex-dropin -- third_party/memex | ForEach-Object {
  if ($_ -match '^[0-9]+ blob ([0-9a-f]{40})\t(.*)$') { $a[$matches[2]] = $matches[1] }
}
Write-Output ('mimo files: ' + $m.Count + '  argon files: ' + $a.Count)
$diff = 0; $same = 0; $onlyMimo = @(); $onlyArgon = @()
foreach ($k in $m.Keys) {
  if (-not $a.ContainsKey($k)) { $onlyMimo += $k; continue }
  if ($m[$k] -ne $a[$k]) { $diff++; if ($diff -le 15) { Write-Output ("  DIFF " + $k + "  mimo=" + $m[$k].Substring(0,8) + " argon=" + $a[$k].Substring(0,8)) } } else { $same++ }
}
foreach ($k in $a.Keys) { if (-not $m.ContainsKey($k)) { $onlyArgon += $k } }
Write-Output ("same=" + $same + " diff=" + $diff + " onlyMimo=" + $onlyMimo.Count + " onlyArgon=" + $onlyArgon.Count)
$onlyMimo | Select-Object -First 10 | ForEach-Object { Write-Output ("  onlyMimo: " + $_) }
$onlyArgon | Select-Object -First 10 | ForEach-Object { Write-Output ("  onlyArgon: " + $_) }
