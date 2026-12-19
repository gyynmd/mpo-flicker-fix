#Requires -RunAsAdministrator

$path = 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm'
if (Get-ItemProperty -Path $path -Name 'OverlayTestMode' -ErrorAction SilentlyContinue) {
    Remove-ItemProperty -Path $path -Name 'OverlayTestMode'
    Write-Host 'OverlayTestMode removed. Reboot to apply.'
} else {
    Write-Host 'OverlayTestMode is already absent.'
}
