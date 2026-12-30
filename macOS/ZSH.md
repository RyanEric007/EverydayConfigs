# Zsh for Apple Silicon Macs

The [macOS .zshrc](./.zshrc) is the source for this setup. It uses the built-in Zsh shell and works with Homebrew under `/opt/homebrew`.

## Install for your account

From the root of the cloned EverydayConfigs repository, review the file and run this in Zsh. It checks the syntax and backs up an existing config before replacing it.

```zsh
(
    set -e
    /bin/zsh -n macOS/.zshrc
    if [[ -e ~/.zshrc ]]; then
        backup=$(mktemp "$HOME/.zshrc.backup.XXXXXXXX")
        cp -p ~/.zshrc "$backup"
        echo "Backup saved to $backup"
    fi
    cp macOS/.zshrc ~/.zshrc
)
```

Open a new Terminal tab. This setup does not require changing the root login shell.

## Upgrading from the previous version

History now uses `~/.zsh_history`. Installing the file alone leaves older entries in `~/.cache/zsh/history`. To import them once, run the following in a new Zsh session. Skip this step if your history was already merged.

```zsh
if [[ -s ~/.cache/zsh/history ]]; then
    fc -R ~/.cache/zsh/history && fc -AI ~/.zsh_history
fi
```

## Tools and shortcuts

- Homebrew can initialize in `~/.zprofile`. The config also handles interactive shells that skip that file.
- Homebrew Python 3.14 is preferred when installed. Activated virtual environments take priority.
- `u` updates Homebrew, upgrades packages and runs cleanup.
- `venv`, `activate` and `uvr` create a uv environment, activate .venv and run a command with uv.
- `dps` lists running containers. `dc` runs Docker Compose.
- `tsips` and `tsme` show Tailscale addresses and require jq. Use `tsping <hostname>` to ping a peer.
- Homebrew's zsh-autosuggestions and zsh-syntax-highlighting plugins load when installed.

## Verify

```zsh
echo "$HISTFILE"
whence -a python pip uv brew docker
whence -w tsips tsme tsping
```
