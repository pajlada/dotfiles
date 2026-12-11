# zmodload zsh/zprof

autoload -U colors && colors

ps1_user="%(!.%{$fg[red]%}.%{$fg[green]%})%n"
ps1_host="%{$fg[blue]%}%M"
ps1_remote_host="%{$fg[red]%}%M"
ps1_remote_prefix="%{$fg[red]%}R>"
ps1_path="%{$fg[cyan]%}[%~]"
ps1_suffix="%(?.%{$fg[green]%}.%{$fg[red]%})%(!.#.$)"
ps1_prefix=""

if [ -n "$LEVELS_OF_VIM" ]; then
    ps1_prefix="$ps1_prefix%B%{$fg[red]%}(VIM+$LEVELS_OF_VIM)%{$reset_color%}%b "
fi

if [ -z "$SSH_CLIENT" ]; then
    # Local login
    PS1="$ps1_prefix%B$ps1_user $ps1_host%b$ps1_path%B$ps1_suffix%{$reset_color%}%b "
else
    # Login through SSH
    PS1="$ps1_prefix%B$ps1_remote_prefix$ps1_user $ps1_remote_host%b$ps1_path%B$ps1_suffix%{$reset_color%}%b "
fi

[ -f "$HOME/.config/aliasrc" ] && source "$HOME/.config/aliasrc"

# Aliases that are maybe system-specific and not meant to be part of the git repo
[ -f "$HOME/.config/aliasrc_local" ] && source "$HOME/.config/aliasrc_local"

# ZSH configurations that are not meant to be part of the git repo
[ -f "$HOME/.config/zsh/.zsh_local" ] && source "$HOME/.config/zsh/.zsh_local"

[ -f "$HOME/.config/zsh/.zsh_commands" ] && source "$HOME/.config/zsh/.zsh_commands"
[ -f "$HOME/.config/zsh/.zsh_bindkeys" ] && source "$HOME/.config/zsh/.zsh_bindkeys"

autoload -U compaudit compinit
zmodload zsh/complist
setopt auto_menu
setopt complete_in_word
setopt always_to_end
zstyle ':completion:*:*:*:*:*' menu select

# yoinked from https://github.com/ohmyzsh/ohmyzsh/blob/master/lib/completion.zsh
# case insensitive (all), partial-word and substring completion
if [[ "$CASE_SENSITIVE" = true ]]; then
  zstyle ':completion:*' matcher-list 'r:|=*' 'l:|=* r:|=*'
else
  if [[ "$HYPHEN_INSENSITIVE" = true ]]; then
    zstyle ':completion:*' matcher-list 'm:{a-zA-Z-_}={A-Za-z_-}' 'r:|=*' 'l:|=* r:|=*'
  else
    zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
  fi
fi
unset CASE_SENSITIVE HYPHEN_INSENSITIVE

# Complete . and .. special directories
zstyle ':completion:*' special-dirs true

zstyle ':completion:*' list-colors ''
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'

if [[ "$OSTYPE" = solaris* ]]; then
  zstyle ':completion:*:*:*:*:processes' command "ps -u $USER -o pid,user,comm"
else
  zstyle ':completion:*:*:*:*:processes' command "ps -u $USER -o pid,user,comm -w -w"
fi

# disable named-directories autocompletion
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories

# Use caching so that commands like apt and dpkg complete are useable
zstyle ':completion::complete:*' use-cache 1
zstyle ':completion::complete:*' cache-path $ZSH_CACHE_DIR

# Don't complete uninteresting users
zstyle ':completion:*:*:*:users' ignored-patterns \
        adm amanda apache at avahi avahi-autoipd beaglidx bin cacti canna \
        clamav daemon dbus distcache dnsmasq dovecot fax ftp games gdm \
        gkrellmd gopher hacluster haldaemon halt hsqldb ident junkbust kdm \
        ldap lp mail mailman mailnull man messagebus  mldonkey mysql nagios \
        named netdump news nfsnobody nobody nscd ntp nut nx obsrun openvpn \
        operator pcap polkitd postfix postgres privoxy pulse pvm quagga radvd \
        rpc rpcuser rpm rtkit scard shutdown squid sshd statd svn sync tftp \
        usbmux uucp vcsa wwwrun xfs '_*'

# ... unless we really want to.
zstyle '*' single-ignored show
# zstyle ':completion:*' menu select
compinit

HISTSIZE=500000
SAVEHIST=500000
HISTFILE="$HOME/.cache/zsh/zsh_history"
# Share history between terminals
setopt SHARE_HISTORY
# Don't store history entries that start with a space
setopt HIST_IGNORE_SPACE

# Don't close the terminal when pressing CTRL+D
setopt IGNORE_EOF

# Change word-selection style to be like bash. This makes alt+backspace delete "bar" in "foo/bar" instead of the entire thing.
autoload -U select-word-style
select-word-style bash

# hide sway's "Proprietary GPU drivers are not supported by sway" warning.
export SWAY_UNSUPPORTED_GPU=true

# Application configs. maybe this should go in another file at some point?
export BC_ENV_ARGS="-l $HOME/.config/bc/config"
export ANSIBLE_NOCOWS=1
export QT_AUTO_SCREEN_SCALE_FACTOR=0

# For custom-built version of git
export GIT_PRINT_HEADER_EVERY_HUNK=1
export GIT_RUN_ON_NEW_HUNK="tput reset
tmux clear-history"

export RUST_LOG="info"

export CTEST_PARALLEL_LEVEL=30

stty -ixon

if [ -f "$HOME/.cargo/env" ]; then
    # Rust - only there on my macos installation
    source "$HOME/.cargo/env"
fi

# Include ~/.local/bin in PATH
export PATH="$HOME/.local/bin:$PATH"

# Include ~/.cargo/bin in PATH
export PATH="$PATH:$HOME/.cargo/bin"

# Append dotfiles scripts to PATH
export PATH="$PATH:$HOME/git/dotfiles/scripts"

if [[ "$OSTYPE" == 'darwin'* ]]; then
    export PATH="$PATH:/opt/homebrew/bin"

    # feel free to hard-code this if you think this is too slow
    USER_PYTHON_BIN_PATH="$(python3 -m site --user-base)/bin"
    export PATH="$PATH:$USER_PYTHON_BIN_PATH"
fi

# Not sure if this is necessary - let's assume no for now
# export XDG_CURRENT_DESKTOP="sway"

# Ensure CMake always outputs color diagnostics. Especially useful when building with Ninja
export CMAKE_COLOR_DIAGNOSTICS="ON"

# Default to exporting a compile_commands.json file for CMake projects
export CMAKE_EXPORT_COMPILE_COMMANDS="ON"

# fixes runelite not scaling correctly on sway
export _JAVA_AWT_WM_NONREPARENTING=1

# output on failure in ctest
export CTEST_OUTPUT_ON_FAILURE=1

# zprof
