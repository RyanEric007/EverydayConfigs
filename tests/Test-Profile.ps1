# Run with pwsh -NoProfile -File tests/Test-Profile.ps1
$ErrorActionPreference = 'Stop'
function tailscale {
    $global:LASTEXITCODE = 0
    '{"Self":{"HostName":"local","TailscaleIPs":["100.64.0.1"]},"Peer":{"a":{"HostName":"peer","TailscaleIPs":["100.64.0.2","fd7a::2"]}}}'
}
function Clear-RecycleBin { throw 'Unexpected deletion' }
function py { 'original launcher' }
. "$PSScriptRoot/../Windows/Microsoft.PowerShell_profile.ps1"
if ((py) -ne 'original launcher') { throw 'Launcher shadowed' }
if ((tsme).Host -ne 'local' -or (tsips).IPv6 -ne 'fd7a::2') { throw 'Address parsing failed' }
eb -WhatIf
'PowerShell checks passed'
