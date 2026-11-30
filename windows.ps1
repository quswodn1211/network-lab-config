$ErrorActionPreference = 'Stop'
$cfg = ConvertFrom-StringData (Get-Content -Raw (Join-Path $PSScriptRoot '.env'))
$local = Get-NetIPAddress -AddressFamily IPv4 | Select-Object -ExpandProperty IPAddress
[pscustomobject]@{
    ExpectedClientIP = $cfg.WINDOWS_IP
    ClientIPPresent = $local -contains $cfg.WINDOWS_IP
    DatabaseTCP = Test-NetConnection $cfg.DB_SERVER_IP -Port ([int]$cfg.DB_PORT) -InformationLevel Quiet
}
Invoke-RestMethod "http://$($cfg.GATEWAY_IP):$($cfg.GATEWAY_PORT)/health" -TimeoutSec 5
