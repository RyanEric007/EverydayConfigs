# Zsh for Apple Silicon Macs

[Open apple-silicon.zshrc](apple-silicon.zshrc) · [All platforms](../README.md)

## Preview

From the repository root, review the file and check its syntax. Start a fresh Zsh session with `zsh -f` in the repository root before running these commands.

```zsh
zsh -n macOS/apple-silicon.zshrc && source macOS/apple-silicon.zshrc
```

Type `exit` to return. Shell startup may write history or caches. To keep selected settings, back up `~/.zshrc` and merge the sections you want in an editor.

```zsh
if [ -f ~/.zshrc ]; then
    backup=$(mktemp "$HOME/.zshrc.backup.XXXXXXXX") && cp -p ~/.zshrc "$backup" && echo "Saved $backup"
fi
```

Check the edited file with `zsh -n ~/.zshrc` and open a second terminal. If startup fails, restore the saved copy from the original session.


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
