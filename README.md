# Everyday Configs

Shell profiles I use on Windows, Linux and Apple Silicon Macs. Pick a platform to see the shortcuts, or open the actual startup file to review what runs in your shell.

| Platform | Setup guide | Profile |
| --- | --- | --- |
| Windows | [PowerShell 7](Windows/Powershell.md) | [Microsoft.PowerShell_profile.ps1](Windows/Microsoft.PowerShell_profile.ps1) |
| macOS | [Zsh and Homebrew](macOS/ZSH.md) | [apple-silicon.zshrc](macOS/apple-silicon.zshrc) |
| Ubuntu | [Bash and APT](Debian/Ubuntu.md) | [ubuntu.bashrc](Debian/ubuntu.bashrc) |
| Debian | [Zsh and APT](Debian/Zsh.md) | [debian.zshrc](Debian/debian.zshrc) |
| Fedora | [Bash and DNF](RHEL/Fedora.md) | [fedora.bashrc](RHEL/fedora.bashrc) |
| AlmaLinux 10 | [Bash and DNF](RHEL/Alma10.md) | [alma10.bashrc](RHEL/alma10.bashrc) |

[Try a profile](#try-a-profile) · [Run tests](#test-the-profiles) · [AI guides](#ai-workspace-guides) · [Other references](#editor-ssh-and-maintenance-references)

## Try a profile

Start in the repository root. Read the file before loading it. Profiles can change command names, history, search paths and package management shortcuts. Keep your original terminal open while testing a second shell.

```bash
# Start a separate interactive Bash session on Ubuntu
bash --noprofile --rcfile "$PWD/Debian/ubuntu.bashrc" -i
```

Type `exit` to return. For Windows and Zsh, follow the platform guide. Merge the functions you want into a backed-up profile. Keep local credentials and machine-specific settings outside Git.

## Test the profiles

Run `bash tests/check-shells.sh` with Bash and Zsh installed. Run `pwsh -NoProfile -File tests/Test-Profile.ps1` for PowerShell. The tests use sample peer data and a simulated Recycle Bin command. They do not install profiles or upgrade packages.

## AI workspace guides

[Browse all AI guides](AI/)

- [AI workspace handbook](AI/AI-Workspace-Handbook.md) covers AGENTS.md, MEMORY.md, handoffs and reusable project instructions.
- [PowerShell MCP setup](AI/PowerShell-MCP.md) includes the Python server, registration commands, verification and troubleshooting.

## Editor, SSH and maintenance references

- [Vim configuration](Vim/Vim.md) covers editing shortcuts, folding and the status line.
- [SSH client template](Miscellaneous/ssh-config-template) provides a starting point for local host entries.
- [Maintenance notes](docs/maintenance.md) explain changes to older scripts and shortcuts.
