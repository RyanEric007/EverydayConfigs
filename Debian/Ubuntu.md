# Bash for Ubuntu 26.04

[Open ubuntu.bashrc](ubuntu.bashrc) · [All platforms](../README.md)

## Preview

From the repository root, review the file and check its syntax. The second command starts a separate interactive Bash session.

```bash
bash -n Debian/ubuntu.bashrc && bash --noprofile --rcfile "$PWD/Debian/ubuntu.bashrc" -i
```

Type `exit` to return. Shell startup may write history or caches. To keep selected settings, back up `~/.bashrc` and merge the sections you want in an editor.

```bash
if [ -f ~/.bashrc ]; then
    backup=$(mktemp "$HOME/.bashrc.backup.XXXXXXXX") && cp -p ~/.bashrc "$backup" && echo "Saved $backup"
fi
```

Check the edited file with `bash -n ~/.bashrc` and open a second terminal. If startup fails, restore the saved copy from the original session.

## Shortcuts

Use Ctrl+P to change the prompt layout. The optional `n` shortcut uses Nala. `aptcleanup` runs autoremove and autoclean separately from upgrades. The `u` shortcut runs `sudo apt update && sudo apt full-upgrade`. Review package changes before confirming.
