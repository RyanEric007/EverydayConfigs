# PowerShell MCP for Codex on Windows

Run a local Python server that exposes four read-only Windows checks and one optional UAC test. Codex starts the server and exchanges JSON-RPC messages over standard input and output. Each call starts a fresh PowerShell process. It cannot take over an existing terminal or inherit its variables.

See the [AI workspace handbook](AI-Workspace-Handbook.md) for project instructions, memory and handoffs.

## Set up a new project

Use a regular PowerShell 7 terminal with Python, uv and the Codex CLI available. If the project already exists, skip initialization and go to [verification](#verify-the-connection).

```powershell
Get-Command pwsh, uv, codex
New-Item -ItemType Directory -Force "$HOME\MCP\PowerShell"
Set-Location "$HOME\MCP\PowerShell"
uv init --bare
uv add "mcp[cli]>=1.12,<2"
```

If Codex is missing, one installation option is `npm install -g @openai/codex` with Node.js LTS. Reopen your terminal and run `codex login` if needed. The optional Inspector also requires npm and npx.

## Save as server.py

Use a trusted directory and check the executable resolved by Python before approving any elevation. The example uses the v1 Python SDK. Only functions with `@mcp.tool()` are exposed. Keep the general command runner private.

```python
import base64
import shutil
import subprocess

from mcp.server.fastmcp import FastMCP

mcp = FastMCP("PowerShell")


PWSH = shutil.which("pwsh.exe")

if not PWSH:
    raise FileNotFoundError("PowerShell 7 not found in PATH")


def execute(command: str) -> str:
    result = subprocess.run(
        [
            PWSH,
            "-NoLogo",
            "-NoProfile",
            "-NonInteractive",
            "-Command",
            "$ErrorActionPreference = 'Stop'; " + command,
        ],
        capture_output=True,
        encoding="utf-8",
        errors="replace",
        timeout=60,
    )

    if result.returncode != 0:
        raise RuntimeError(result.stderr or "Command failed")

    return result.stdout.strip()


@mcp.tool()
def system_info() -> str:
    """Retrieve Windows system information."""
    return execute("""
        Get-ComputerInfo |
        Select-Object CsName, WindowsProductName,
        OsVersion, OsArchitecture, CsTotalPhysicalMemory |
        ConvertTo-Json
    """)


@mcp.tool()
def disk_usage() -> str:
    """Retrieve local filesystem disk usage."""
    return execute("""
        Get-PSDrive -PSProvider FileSystem |
        Select-Object Name, Used, Free |
        ConvertTo-Json
    """)


@mcp.tool()
def running_services() -> str:
    """List running Windows services."""
    return execute("""
        Get-CimInstance Win32_Service |
        Where-Object State -eq 'Running' |
        Select-Object Name, DisplayName, State |
        ConvertTo-Json
    """)


@mcp.tool()
def top_processes() -> str:
    """Show the ten highest memory-consuming processes."""
    return execute("""
        Get-Process |
        Sort-Object WorkingSet64 -Descending |
        Select-Object -First 10 Name, Id, WorkingSet64 |
        ConvertTo-Json
    """)


@mcp.tool()
def test_admin_access() -> str:
    """Request Windows UAC approval and verify elevation."""
    script = """
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = [Security.Principal.WindowsPrincipal]::new($identity)

        if ($principal.IsInRole(
            [Security.Principal.WindowsBuiltInRole]::Administrator
        )) {
            exit 0
        }

        exit 1
    """

    encoded = base64.b64encode(
        script.encode("utf-16-le")
    ).decode("ascii")

    return execute(f"""
        $process = Start-Process `
            -FilePath '{PWSH}' `
            -ArgumentList '-NoProfile -EncodedCommand {encoded}' `
            -Verb RunAs `
            -WindowStyle Hidden `
            -Wait `
            -PassThru

        if ($process.ExitCode -eq 0) {{
            'Administrator access verified.'
        }} else {{
            'Administrator access failed.'
        }}
    """)


if __name__ == "__main__":
    mcp.run(transport="stdio")
```

## Register once

```powershell
codex mcp add powershell -- uv --directory "$HOME\MCP\PowerShell" run server.py
codex mcp get powershell
```

## Verify the connection

```powershell
Set-Location "$HOME\MCP\PowerShell"
uv run python -c "import server; print(server.PWSH); print(server.disk_usage())"
codex
```

Inside Codex, enter `/mcp`, then ask “Use the powershell MCP server to call disk_usage and top_processes.” The first command above tests Python and PowerShell directly. The Codex request tests the complete connection.

| Tool | Expected result |
| --- | --- |
| `disk_usage` | Used and free bytes by filesystem drive. Multiple drives may share the same volume. |
| `top_processes` | Ten processes ranked by working set in bytes |
| `system_info` | Computer name, OS version, architecture and physical memory |
| `running_services` | Names and display names for running services |
| `test_admin_access` | An elevated child checks its administrator role and exits. The server stays at its original privilege level. |

Only run the last test intentionally. Review the resolved executable and UAC prompt before consenting. Skip elevation if the executable is unfamiliar. The test grants no ongoing administrator access.

## Restart after editing

Save the file, finish active tasks and exit the Codex client using the server. Reopen the desktop app or run `codex` again for a CLI session. Repeating `codex mcp add` can update the registration while an existing session keeps using old code.

If a window hangs, inspect processes from a separate PowerShell window first.

```powershell
Get-Process -Name '*codex*' |
    Select-Object Id, SessionId, ProcessName, MainWindowTitle
```

As a last resort, use `Stop-Process -Id <verified-id>` with the current ID of the stuck client only. Stopping every match can interrupt other sessions, file writes and the sandbox service. Session IDs alone cannot identify the stuck client.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Enabled with Auth Unsupported | Local STDIO does not need an OAuth login. Call a tool to verify execution. |
| WinError 2 | Check the printed executable path. Store installs can differ from the standard PowerShell 7 path. Compare a fresh launch with the running client. |
| npx missing | Install Node.js LTS, restart the terminal and verify `npx --version`. Run `uv run mcp dev server.py` for Inspector. |
| Blank terminal or JSON validation error | `uv run server.py` waits for protocol messages. Use Inspector or Codex to send requests. Keep diagnostic logging on stderr. |

[Codex MCP configuration](https://developers.openai.com/codex/mcp/) · [Python SDK](https://github.com/modelcontextprotocol/python-sdk) · [PowerShell Start-Process](https://learn.microsoft.com/powershell/module/microsoft.powershell.management/start-process)
