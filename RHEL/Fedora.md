# Bash for Fedora

[Open fedora.bashrc](fedora.bashrc) · [All platforms](../README.md)

## Preview

From the repository root, review the file and check its syntax. The second command starts a separate interactive Bash session.

```bash
bash -n RHEL/fedora.bashrc && bash --noprofile --rcfile "$PWD/RHEL/fedora.bashrc" -i
```

Type `exit` to return. Shell startup may write history or caches. To keep selected settings, back up `~/.bashrc` and merge the sections you want in an editor.

```bash
if [ -f ~/.bashrc ]; then
    backup=$(mktemp "$HOME/.bashrc.backup.XXXXXXXX") && cp -p ~/.bashrc "$backup" && echo "Saved $backup"
fi
```

Check the edited file with `bash -n ~/.bashrc` and open a second terminal. If startup fails, restore the saved copy from the original session.

## Shortcuts

The `ports` shortcut uses lsof with sudo. `myip` contacts the AWS public IP endpoint. The `u` shortcut runs `sudo dnf upgrade`. Review package changes before confirming.
