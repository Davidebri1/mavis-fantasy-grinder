$ErrorActionPreference='SilentlyContinue'
$p = 'C:/Users/D/Documents/collider_flutter_ARGON_8474'
Write-Output '### DIFF tools/collider_config.py'
git -C $p diff -- tools/collider_config.py
Write-Output '### DIFF web/configurator.html'
git -C $p diff -- web/configurator.html
Write-Output '### DIFF tools/cloudflare_worker.js'
git -C $p diff -- tools/cloudflare_worker.js
Write-Output '### HEAD version of collider_config.py key lines'
git -C $p show HEAD:tools/collider_config.py | Select-String -Pattern 'sk-' | Select-Object -First 10
Write-Output '### is there a gitignore for these'
git -C $p check-ignore -v tools/collider_config.py web/configurator.html
Write-Output '### git log for these files'
git -C $p log --oneline -3 -- tools/collider_config.py web/configurator.html
