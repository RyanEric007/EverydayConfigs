# Ubuntu 26.04.1 LTS

Back up your profile and open it in Vim. Replace its contents with the configuration below.

```sh
cp -p ~/.bashrc ~/.bashrc.bak."$(date +%Y%m%d-%H%M%S)" && vim ~/.bashrc
```

## .bashrc

```bash
# ~/.bashrc | Ubuntu 26.04 LTS
[[ $- == *i* ]] || return

shopt -s histappend checkwinsize globstar
HISTSIZE=1000
HISTFILESIZE=2000
HISTCONTROL=ignoreboth
HISTFILE="$HOME/.bash_history"

if [[ -x /usr/bin/lesspipe ]]; then
    eval "$(SHELL=/bin/sh /usr/bin/lesspipe)"
fi
if [[ -z ${debian_chroot:-} && -r /etc/debian_chroot ]]; then
    debian_chroot=$(</etc/debian_chroot)
fi

# Prompt settings
PROMPT_ALTERNATIVE=twoline  # twoline, oneline, backtrack
NEWLINE_BEFORE_PROMPT=yes
SHOW_TIMESTAMP=yes
force_color_prompt=yes
VIRTUAL_ENV_DISABLE_PROMPT=1

configure_prompt() {
    local frame='\[\e[32m\]' info='\[\e[1;34m\]' symbol='🐧'
    local reset='\[\e[0m\]' bold='\[\e[1m\]' title='' prefix
    if (( EUID == 0 )); then
        frame='\[\e[94m\]'
        info='\[\e[1;31m\]'
        symbol='💀'
    fi
    case ${TERM:-} in
        xterm*|rxvt*|Eterm|aterm|kterm|gnome*|alacritty*)
            title='\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]' ;;
    esac
    # Expand names at display time without starting a subprocess.
    prefix='${debian_chroot:+($debian_chroot) }${VIRTUAL_ENV:+(${VIRTUAL_ENV##*/}) }'
    if [[ $force_color_prompt != yes || ${TERM:-dumb} == dumb ]]; then
        PS1=$prefix'\u@\h:\w\$ '
        return
    fi
    case $PROMPT_ALTERNATIVE in
        oneline)
            PS1=$title$prefix$info'\u@\h'$reset':'$frame'\w'$reset'\$ ' ;;
        backtrack)
            PS1=$title$prefix'\[\e[1;31m\]\u@\h'$reset':\[\e[1;34m\]\w'$reset'\$ ' ;;
        *)
            PS1=$title$frame'┌──'$prefix'('$info'\u'$symbol'\h'$frame')-['$bold'\w'$reset$frame']\n└─'$info'\$ '$reset ;;
    esac
}
configure_prompt

__bash_prompt_command() {
    local status=$? cols=${COLUMNS:-80}
    history -a
    history -n
    # Put the clock on the spacer line so long paths cannot obscure it.
    if [[ $NEWLINE_BEFORE_PROMPT == yes ]]; then
        if [[ $SHOW_TIMESTAMP == yes && ${TERM:-dumb} != dumb ]] && (( cols >= 21 )); then
            printf '\r\e[%dG%(%Y-%m-%d %H:%M:%S)T' "$((cols - 19))" -1
        fi
        printf '\n'
    fi
    return "$status"
}

# Preserve existing hooks, including a multi-command string, across reloads.
declare -a PROMPT_COMMAND
for __hook in "${PROMPT_COMMAND[@]}"; do
    [[ $__hook == __bash_prompt_command ]] && break
done
if [[ ${__hook:-} != __bash_prompt_command ]]; then
    PROMPT_COMMAND=(__bash_prompt_command "${PROMPT_COMMAND[@]}")
fi
unset __hook

toggle_oneline_prompt() {
    if [[ $PROMPT_ALTERNATIVE == oneline ]]; then
        PROMPT_ALTERNATIVE=twoline
    else
        PROMPT_ALTERNATIVE=oneline
    fi
    configure_prompt
}
if [[ ${TERM:-dumb} != dumb ]]; then
    bind -x '"\C-p":toggle_oneline_prompt'
fi

# Terminal colors
if [[ -x /usr/bin/dircolors ]]; then
    if [[ -r ~/.dircolors ]]; then
        eval "$(/usr/bin/dircolors -b ~/.dircolors)"
    else
        eval "$(/usr/bin/dircolors -b)"
    fi
    export LS_COLORS="${LS_COLORS:-}:ow=30;44:"
fi
export LESS_TERMCAP_mb=$'\e[1;31m' LESS_TERMCAP_md=$'\e[1;36m'
export LESS_TERMCAP_so=$'\e[1;33m' LESS_TERMCAP_us=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m' LESS_TERMCAP_se=$'\e[0m' LESS_TERMCAP_ue=$'\e[0m'

alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias ls='ls --color=auto'
alias ll='ls -rthla'
alias lll='ls -lh --group-directories-first'
alias la='ls -A'
alias l='ls -CF'
alias lt='ls -ltrh'
alias ip='ip --color=auto'
alias myip='curl -fsS --max-time 8 https://checkip.amazonaws.com'
alias ports='sudo ss -lntp'
alias grep='grep --color=auto'
alias egrep='grep -E'
alias fgrep='grep -F'
alias diff='diff --color=auto'
alias py='python3'
alias ipy='ipython3'
alias pip='python3 -m pip'
alias ..='cd ..'
alias ...='cd ../..'

# Review package removals before confirming. Nala is optional.
alias u='sudo apt update && sudo apt full-upgrade'
alias n='sudo nala update && sudo nala upgrade --full'
alias aptcleanup='sudo apt autoremove && sudo apt autoclean'

alias c='clear'
alias q='exit'
alias mkd='mkdir -p'
unalias path 2>/dev/null || :
path() { printf '%s\n' "${PATH//:/$'\n'}"; }
alias g='git'
alias v='vim'
alias h='history'

export EDITOR=vim VISUAL=vim PAGER=less
[[ -r ~/.bash_aliases ]] && . ~/.bash_aliases
if ! shopt -oq posix && [[ -z ${BASH_COMPLETION_VERSINFO+x} ]]; then
    if [[ -r /usr/share/bash-completion/bash_completion ]]; then
        . /usr/share/bash-completion/bash_completion
    elif [[ -r /etc/bash_completion ]]; then
        . /etc/bash_completion
    fi
fi
```

## Check and load

Run this in an interactive Bash terminal. A fresh shell avoids carrying over old prompt hooks.

```bash
bash -n ~/.bashrc && exec bash
```

Press **Ctrl+P** to switch between one-line and two-line prompts. Use the up arrow for command history.

| Command | Action |
| --- | --- |
| `u` | Refresh APT and run a full upgrade |
| `n` | Run a full upgrade with Nala, if installed |
| `aptcleanup` | Remove unused dependencies and clear obsolete cached packages |

Review proposed removals before confirming.

## Optional root profile

Run `sudo -i` to open a root login shell. Back up and edit root’s profile separately using the steps above. Review the configuration before running it as root.
