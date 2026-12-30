# Zsh for Apple Silicon Macs

The complete [macOS .zshrc](./.zshrc) is included below. It uses the built-in Zsh shell and works with Homebrew under `/opt/homebrew`.

## Complete ~/.zshrc

Copy this block into `~/.zshrc`, or follow the installation steps below to use the file from the repository.

```zsh
# macOS · Apple Silicon · interactive Zsh
[[ -o interactive ]] || return

# Keep privileged shells independent of user plugins and completion caches.
if (( EUID == 0 )); then
    PATH=/usr/bin:/bin:/usr/sbin:/sbin
    fpath=(/usr/share/zsh/$ZSH_VERSION/functions /usr/share/zsh/site-functions)
    PROMPT='%F{red}┌─%F{white}%n🍎%m%F{red} [%~]%f
%F{red}└─%F{white}# %f'
    RPROMPT='%F{yellow}%*%f'
    alias rm='rm -i' cp='cp -i' mv='mv -i'
    return
fi

# Login shells initialize Homebrew in ~/.zprofile.
typeset -gU path PATH fpath
if [[ -x /opt/homebrew/bin/brew && ( $HOMEBREW_PREFIX != /opt/homebrew || :$PATH: != *:/opt/homebrew/bin:* ) ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
fi

# Keep Python 3.14 as the default. Activated environments take precedence.
for _rj_dir in /opt/homebrew/opt/python@3.14/libexec/bin \
    "$HOME/Library/Python/3.14/bin" "$HOME/.local/bin" \
    "$HOME/.lmstudio/bin" "$HOME/.grok/bin"; do
    [[ -d $_rj_dir ]] && path=("$_rj_dir" "${path[@]}")
done
[[ -d $HOME/.docker/bin ]] && path+=("$HOME/.docker/bin")
[[ -n $CONDA_PREFIX && -d $CONDA_PREFIX/bin ]] && path=("$CONDA_PREFIX/bin" "${path[@]}")
[[ -n $VIRTUAL_ENV && -d $VIRTUAL_ENV/bin ]] && path=("$VIRTUAL_ENV/bin" "${path[@]}")

# History is persistent. Only completion data belongs in the cache.
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=50000
unsetopt INC_APPEND_HISTORY INC_APPEND_HISTORY_TIME NULL_GLOB
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS
setopt HIST_EXPIRE_DUPS_FIRST HIST_FIND_NO_DUPS HIST_VERIFY
setopt NOMATCH EXTENDED_GLOB NO_CASE_GLOB NO_BEEP INTERACTIVE_COMMENTS PIPE_FAIL

# Completion
for _rj_dir in /opt/homebrew/share/zsh/site-functions \
    "$HOME/.docker/completions" "$HOME/.grok/completions/zsh"; do
    [[ -d $_rj_dir ]] && fpath=("$_rj_dir" "${fpath[@]}")
done
unset _rj_dir
autoload -Uz compinit add-zsh-hook
if [[ -d $XDG_CACHE_HOME/zsh ]] || mkdir -p -m 700 "$XDG_CACHE_HOME/zsh"; then
    compinit -d "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"
else
    compinit -D
fi

# Prompt and terminal title
PROMPT='%F{green}┌─%F{blue}%n🍏%m%F{green} [%~]%f
%F{green}└─%F{blue}$ %f'
RPROMPT='%F{yellow}%*%f'
_rj_precmd() {
    local rc=$? title
    if [[ -t 1 && $TERM != dumb ]]; then
        title=${(%):-%n@%m: %~}
        printf '\033]0;%s\007' "${title//[[:cntrl:]]/}"
    fi
    (( rc )) && print -P "%F{red}[exit $rc]%f"
    return 0
}
add-zsh-hook precmd _rj_precmd

# Everyday commands
export EDITOR=vim VISUAL=vim PAGER=less
alias ls='ls -G' ll='ls -lahG' la='ls -laG' l='ls -lG' lt='ls -ltrhG'
alias ..='cd ..' ...='cd ../..'
alias rm='rm -i' cp='cp -i' mv='mv -i'
alias grep='grep --color=auto' c=clear h='fc -l 1' q=exit
alias finder='open .' reload='exec zsh -l' zshrc='vim ~/.zshrc'
alias pathlist='print -l -- $path'
alias py=python3
if (( $+commands[ipython3] )); then
    alias ipy=ipython3
elif (( $+commands[ipython] )); then
    alias ipy=ipython
fi
alias venv='uv venv' activate='source .venv/bin/activate' uvr='uv run' jlab='jupyter lab'
alias dps='docker ps' dpa='docker ps -a' dc='docker compose'
alias dcu='docker compose up -d' dcd='docker compose down' dlogs='docker compose logs -f'
if (( $+commands[brew] )); then
    export HOMEBREW_NO_ASK=1 HOMEBREW_NO_ENV_HINTS=1
    alias u='brew update && brew upgrade && brew cleanup'
    alias brewdoctor='brew doctor' bo='brew outdated'
fi

# Networking
alias myip='curl -fsS --max-time 10 https://checkip.amazonaws.com'
alias ports='lsof -nP -iTCP -sTCP:LISTEN'
lip() {
    local iface
    iface=$(route -n get default 2>/dev/null | awk '/interface:/ {print $2}')
    if [[ -n $iface ]] && ipconfig getifaddr "$iface" 2>/dev/null; then
        return 0
    fi
    ipconfig getifaddr en0
}

# Tailscale
if [[ -x /Applications/Tailscale.app/Contents/MacOS/Tailscale ]]; then
    alias tailscale='/Applications/Tailscale.app/Contents/MacOS/Tailscale'
fi
_rj_ts_table() {
    command -v jq >/dev/null || { print -u2 'jq is required. Run brew install jq.'; return 1; }
    command -v tailscale >/dev/null || { print -u2 'Tailscale CLI unavailable.'; return 1; }
    local host ipv4 ipv6
    printf "%-20s %-18s %-40s\n" HOST IPv4 IPv6 ---- ---- ----
    tailscale status --json | jq -r --arg mode "$1" '
        (if $mode == "self" then .Self else .Peer[]? end)
        | select(. != null)
        | [(.HostName // "-"),
           ([.TailscaleIPs[]? | select(contains(":") | not)][0] // "-"),
           ([.TailscaleIPs[]? | select(contains(":"))][0] // "-")]
        | @tsv' |
    while IFS=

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
\t' read -r host ipv4 ipv6; do
        printf "%-20s %-18s %-40s\n" "$host" "$ipv4" "$ipv6"
    done
}
tsips() { _rj_ts_table peers; }
tsme() { _rj_ts_table self; }
tsping() {
    [[ -n $1 ]] || { print -u2 'Usage: tsping <hostname>'; return 1; }
    tailscale ping "$1"
}

# Load syntax highlighting last.
if [[ -r /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
    source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
if [[ -r /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
    source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
```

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
