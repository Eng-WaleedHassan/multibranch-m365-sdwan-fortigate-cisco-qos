<#
.SYNOPSIS
    Configures Windows NetQosPolicy DSCP markings for Microsoft Teams Audio (EF 46), Video (AF41 34), and Sharing (AF21 18).
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param([string]$PolicyStore = 'ActiveStore')

$rules = @(
    @{ Name = 'Teams-Audio-EF46';   App = 'ms-teams.exe'; SrcPortStart = 50000; SrcPortEnd = 50019; Dscp = 46 },
    @{ Name = 'Teams-Video-AF41';   App = 'ms-teams.exe'; SrcPortStart = 50020; SrcPortEnd = 50039; Dscp = 34 },
    @{ Name = 'Teams-Sharing-AF21'; App = 'ms-teams.exe'; SrcPortStart = 50040; SrcPortEnd = 50059; Dscp = 18 }
)

foreach ($r in $rules) {
    if ($PSCmdlet.ShouldProcess($r.Name, "Create NetQosPolicy DSCP $($r.Dscp)")) {
        New-NetQosPolicy -Name $r.Name -AppPathNameMatchCondition $r.App `
            -IPProtocolMatchCondition UDP -IPSrcPortStartMatchCondition $r.SrcPortStart `
            -IPSrcPortEndMatchCondition $r.SrcPortEnd -DSCPAction $r.Dscp -PolicyStore $PolicyStore -ErrorAction SilentlyContinue
        Write-Output "[OK] Applied QoS Policy: $($r.Name) -> DSCP $($r.Dscp)"
    }
}
