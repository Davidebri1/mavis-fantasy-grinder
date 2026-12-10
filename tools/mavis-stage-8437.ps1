$ErrorActionPreference='Continue'
$c='C:\Users\D\Documents\Codex\2026-12-07\how-can-you-help-me-what\work\Collider-8437'
Write-Output ('branch: ' + ((& git -C $c symbolic-ref --short HEAD 2>$null) -join ''))
Write-Output ('remotes: ' + ((@(git -C $c remote)) -join ','))
& git -C $c add -A 2>&1 | Select-Object -First 3
$staged=@(git -C $c diff --cached --name-only)
Write-Output ('staged: ' + $staged.Count)
$pats='sk-[A-Za-z0-9]{20,}|gsk_[A-Za-z0-9]{20,}|GOCSPX-[A-Za-z0-9_-]{10,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}'
$hits=0
foreach($f in $staged){
  $b=@(git -C $c show (':'+$f) 2>$null)
  if($b){ $cc=[regex]::Matches([string]::Join([string][char]10,$b),$pats).Count; if($cc -gt 0){ Write-Output ("SECRET {0} :: {1}" -f $f,$cc); $hits++ } }
}
Write-Output ('secret files staged: ' + $hits)