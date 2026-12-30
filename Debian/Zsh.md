# Zsh for Debian

[Open debian.zshrc](debian.zshrc) · [All platforms](../README.md)

## Preview

From the repository root, review the file and check its syntax. Start a fresh Zsh session with `zsh -f` in the repository root before running these commands.

```zsh
zsh -n Debian/debian.zshrc && source Debian/debian.zshrc
```

Type `exit` to return. Shell startup may write history or caches. To keep selected settings, back up `~/.zshrc` and merge the sections you want in an editor.

```zsh
if [ -f ~/.zshrc ]; then
    backup=$(mktemp "$HOME/.zshrc.backup.XXXXXXXX") && cp -p ~/.zshrc "$backup" && echo "Saved $backup"
fi
```

Check the edited file with `zsh -n ~/.zshrc` and open a second terminal. If startup fails, restore the saved copy from the original session.

## Shortcuts

Review optional plugins and `~/.zsh_aliases` before use. `myip` contacts the AWS public IP endpoint. The `u` shortcut runs `sudo apt update && sudo apt full-upgrade`. Review package changes before confirming.
