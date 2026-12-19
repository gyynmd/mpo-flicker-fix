#Requires -RunAsAdministrator

$path = 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm'
New-ItemProperty -Path $path -Name 'OverlayTestMode' -PropertyType DWord -Value 5 -Force | Out-Null
Write-Host 'MPO disabled (OverlayTestMode = 5). Reboot to apply.'
