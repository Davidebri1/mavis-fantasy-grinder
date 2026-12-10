$ErrorActionPreference='SilentlyContinue'
'=== physical disks ==='
Get-PhysicalDisk | Select-Object DeviceId,MediaType,@{n='SizeGB';e={[math]::Round($_.Size/1GB,1)}},HealthStatus | Format-Table -AutoSize | Out-String
Get-Partition | Where-Object { $_.DriveLetter } | Select-Object DiskNumber,DriveLetter,@{n='SizeGB';e={[math]::Round($_.Size/1GB,1)}} | Format-Table -AutoSize | Out-String
'=== .gitignore in mavis-outlier (full) ==='
Get-Content 'C:\Users\D\mavis-outlier\.gitignore' | Out-String
'=== .gitignore in collider-source-Mimo ==='
Get-Content 'C:\Users\D\Documents\collider-source-Mimo\.gitignore' -ErrorAction SilentlyContinue | Out-String
'=== .gitignore in ARGON_8474 ==='
Get-Content 'C:\Users\D\Documents\collider_flutter_ARGON_8474\.gitignore' -ErrorAction SilentlyContinue | Out-String
'=== gtoons .gitignore ==='
Get-Content 'C:\Users\D\Documents\gtoons\.gitignore' -ErrorAction SilentlyContinue | Out-String