# -------------------------------------
# Variables
# -------------------------------------

export PAGER=/usr/bin/less
export MANPAGER=/usr/bin/less
export LESS='-RMi'
export EDITOR=nvim sheldon edit
export HISTFILE=${HOME}/.zsh_history
export HISTSIZE=10000000
export SAVEHIST=10000000
export WORDCHARS='.-_'

# Delete words with CTRL+W
# https://unix.stackexchange.com/a/392199
autoload -U select-word-style && select-word-style bash
set -o emacs

# Clear SSH related variables in specific condition
if [[ -n "$TMUX" && -n "$SSH_CONNECTION" && -z "$SSH_TTY" ]]; then
    unset SSH_CONNECTION SSH_CLIENT SSH_TTY
fi

# -------------------------------------
# Homebrew
# -------------------------------------

# Pre-expanded `brew shellenv` output; re-expand if Homebrew changes it (saves ~50ms/startup)
export HOMEBREW_PREFIX="/opt/homebrew"
export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
export HOMEBREW_REPOSITORY="/opt/homebrew"
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:${PATH}"
fpath[1,0]="/opt/homebrew/share/zsh/site-functions"
export FPATH
[ -z "${MANPATH-}" ] || export MANPATH=":${MANPATH#:}"
export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"

# -------------------------------------
# Sheldon
# -------------------------------------

# Prevent zsh-autosuggestions from wrapping zeno widgets (Issue #21)
# Must be set before sheldon loads zsh-autosuggestions
ZSH_AUTOSUGGEST_IGNORE_WIDGETS=(
    orig-\*
    beep
    run-help
    set-local-history
    which-command
    yank
    yank-pop
    zle-\*
    zeno-\*
)

# The default fg=8 is invisible: Ghostty's palette 8 is #000000, the same as the background
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#686868'

eval "$(sheldon source)"


# -------------------------------------
# Aliases
# -------------------------------------

source "${HOME}/.alias"


# -------------------------------------
# Completions
# -------------------------------------

# Homebrew
if type brew &>/dev/null; then
    FPATH=$HOMEBREW_PREFIX/share/zsh-completions:$FPATH
fi

# iTerm
if [[ "$TERM_PROGRAM" == "iTerm.app" ]]; then
    test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"
fi

# Docker
export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"

fpath=(~/.zsh/completion $fpath)
zstyle ':completion:*:*:docker:*' option-stacking yes
zstyle ':completion:*:*:docker-*:*' option-stacking yes

autoload -Uz compinit && compinit

# fzf-tab
source ~/ghq/github.com/Aloxaf/fzf-tab/fzf-tab.plugin.zsh
zstyle ':fzf-tab:*' fzf-flags --pointer="" --color="bg+:-1,gutter:#2d2d2d,pointer:#99cc99,prompt:#81A1C1,info:#686868,spinner:#f2777a" --gutter=" " --marker="▌" --scrollbar="▌" --prompt="" --info="hidden"
zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:complete:cd:*' popup-pad 30 0

# zeno.zsh
export ZENO_HOME=$XDG_CONFIG_HOME/zeno
source ~/ghq/github.com/yuki-yano/zeno.zsh/zeno.zsh
if [[ -n $ZENO_LOADED ]]; then
    bindkey " " zeno-auto-snippet
    bindkey '^m' zeno-auto-snippet-and-accept-line
    bindkey '^x ' zeno-insert-space
    bindkey '^x^m' accept-line
fi

# MySQL
export PATH="/opt/homebrew/opt/mysql-client@8.0/bin:$PATH"

