<#
.SYNOPSIS
    Verifies TCP 443 and latency to key Microsoft 365 and Teams endpoints from a branch workstation.
#>
[CmdletBinding()]
param()

$endpoints = @('outlook.office365.com', 'teams.microsoft.com', 'login.microsoftonline.com', 'graph.microsoft.com')
foreach ($ep in $endpoints) {
    $ping = Test-Connection -ComputerName $ep -Count 3 -ErrorAction SilentlyContinue
    $avgMs = if ($ping) { [math]::Round(($ping | Measure-Object Latency -Average).Average, 1) } else { -1 }
    $tcp = (Test-NetConnection -ComputerName $ep -Port 443 -WarningAction SilentlyContinue).TcpTestSucceeded
    [PSCustomObject]@{ Endpoint = $ep; HTTPS_443 = $tcp; AvgLatencyMs = $avgMs }
}
