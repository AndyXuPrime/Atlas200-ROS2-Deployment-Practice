Write-Host "[INFO] IPv4 addresses"
Get-NetIPAddress -AddressFamily IPv4 |
  Select-Object InterfaceAlias, IPAddress, PrefixLength |
  Sort-Object InterfaceAlias |
  Format-Table -AutoSize

Write-Host ""
Write-Host "[INFO] Adapters that may be relevant to Atlas connectivity"
Get-NetAdapter |
  Where-Object { $_.Status -ne "Disabled" } |
  Select-Object Name, InterfaceDescription, Status, MacAddress, LinkSpeed |
  Format-Table -AutoSize

Write-Host ""
Write-Host "[INFO] Testing common Atlas board address"
Test-Connection -Count 2 -ComputerName 192.168.137.100

Write-Host ""
Write-Host "[INFO] Testing common PC camera service port"
Test-NetConnection -ComputerName 192.168.137.101 -Port 5000
