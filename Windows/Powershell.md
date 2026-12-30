# PowerShell 7 on Windows

[Open the profile](Microsoft.PowerShell_profile.ps1) · [All platforms](../README.md)

## Test in a disposable session

From the repository root, start `pwsh -NoProfile`. In the new session run the following.

```powershell
. .\Windows\Microsoft.PowerShell_profile.ps1
Get-Command ll, tsips, tsme, eb
ll | Select-Object -First 5
eb -WhatIf
```

Type `exit` to discard the session. To keep selected functions, back up your current profile first.

```powershell
if (Test-Path -LiteralPath $PROFILE) {
    Copy-Item -LiteralPath $PROFILE -Destination "$PROFILE.$([guid]::NewGuid()).bak" -ErrorAction Stop
} else {
    New-Item -ItemType File -Path $PROFILE -Force | Out-Null
}
notepad.exe $PROFILE
```

Merge the functions you need. Keep `Get-TailnetAddress` with `tsips` and `tsme`. Open another terminal to check startup. If it fails, use `pwsh -NoProfile` to reopen the file and restore the saved copy.

| Shortcut | Behavior |
| --- | --- |
| `ll`, `c` | List hidden and visible items by modification time, or clear the screen |
| `tsips`, `tsme` | Show peer or local addresses using the Tailscale CLI |
| `tsping <name>` | Check a named Tailscale peer |
| `py`, `ipy` | Keep the installed Python launcher or fall back to python. Launch IPython with ipy |
| `myip` | Query the AWS public IP endpoint |
| `u` | Upgrade all WinGet packages including unknown versions, then update uv if present |
| `eb` | Confirm before permanently emptying Recycle Bins. Preview with `eb -WhatIf` |

Loading the file defines functions without running them. Review the scope of `u` before using it. Keep peer names and addresses out of screenshots.
