$ErrorActionPreference='Stop'
$map=Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-argon-map.json' -Raw | ConvertFrom-Json
$repos=@('C:\Users\D\Documents\collider_flutter_ARGON_8474','C:\Users\D\Documents\collider_crouton_alpha','C:\Users\D\Documents\collider_flutter_ARGON_8474_CROUTON_ALPHA','C:\Users\D\Documents\collider_flutter_CLAUDE ARGON')
$targets=@('session-52917-opus','session-37418-rollback-backup','feature/ambient-chat-card')
foreach($x in $repos){
  Write-Output ('=== ' + $x)
  foreach($b in $targets){
    $cur = (& git -C $x rev-parse ("refs/heads/" + $b) 2>$null)
    if(-not $cur){ continue }
    $new = $map.$b
    $rsha = (& git -C $x rev-parse ("refs/remotes/origin/" + $b) 2>$null)
    if($rsha -and $rsha -eq $new){
      if($cur -ne $new){
        $safe=($b -replace '[^A-Za-z0-9]','-')
        & git -C $x branch ("closeout/20261210-pre-secret-scrub-" + $safe) $cur
        & git -C $x update-ref ("refs/heads/" + $b) $new $cur
        Write-Output ("   {0}: {1} -> {2} (preserved old on closeout/ branch)" -f $b, $cur.Substring(0,8), $new.Substring(0,8))
      } else { Write-Output ("   {0}: already {1}" -f $b, $cur.Substring(0,8)) }
    } else {
      Write-Output ("   {0}: local {1} differs from remote {2} - left alone" -f $b, $cur.Substring(0,8), $(if($rsha){$rsha.Substring(0,8)}else{'none'}))
    }
  }
}