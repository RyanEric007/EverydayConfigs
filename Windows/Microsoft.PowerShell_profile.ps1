# PowerShell 7 on Windows. Loading this file only defines functions.
function u {
    if (!(Get-Command winget -ErrorAction SilentlyContinue)) { throw 'WinGet is unavailable.' }
    winget upgrade --all --include-unknown
    if ($LASTEXITCODE -ne 0) { Write-Warning "WinGet exited with $LASTEXITCODE"; return }
    if (Get-Command uv -ErrorAction SilentlyContinue) { uv self update }
}

function eb {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param()
    if ($PSCmdlet.ShouldProcess('Current user recycle bins', 'Permanently empty')) {
        Clear-RecycleBin -Force -ErrorAction Stop
    }
}

# Preserve the Windows Python launcher when present.
if (!(Get-Command py -ErrorAction SilentlyContinue)) {
    function py { python @args }
}
function ipy { python -m IPython @args }

function Get-TailnetAddress {
    param([switch]$Self)
    $json = tailscale status --json
    if ($LASTEXITCODE -ne 0) { throw 'Check the Tailscale client and sign-in status.' }
    $status = $json | ConvertFrom-Json -ErrorAction Stop
    $nodes = if ($Self) { $status.Self } elseif ($status.Peer) {
        $status.Peer.PSObject.Properties | ForEach-Object { $_.Value }
    }
    $nodes | Where-Object { $_ } | Sort-Object HostName | ForEach-Object {
        [pscustomobject]@{
            Host = $_.HostName
            IPv4 = ($_.TailscaleIPs | Where-Object { $_ -notmatch ':' }) -join ', '
            IPv6 = ($_.TailscaleIPs | Where-Object { $_ -match ':' }) -join ', '
        }
    }
}
function tsips { Get-TailnetAddress }
function tsme { Get-TailnetAddress -Self }
function tsping {
    param([Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9:][a-zA-Z0-9.:-]*$')][string]$HostName)
    tailscale ping $HostName
}

function c { Clear-Host }
function ll { Get-ChildItem -Force | Sort-Object LastWriteTime -Descending }
function myip { (Invoke-RestMethod 'https://checkip.amazonaws.com' -TimeoutSec 8).Trim() }
