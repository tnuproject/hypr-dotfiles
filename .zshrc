# The following lines were added by compinstall

zstyle ':completion:*' completer _complete _ignored _approximate
zstyle ':completion:*' matcher-list ''
zstyle :compinstall filename "$HOME/.zshrc"

autoload -Uz compinit
compinit
# End of lines added by compinstall

# nerdfetch
command -v fastfetch >/dev/null && fastfetch

# Exports
# -----------------------------------------------------
export EDITOR=nvim
export PATH="/usr/lib/ccache/bin/:$PATH"

# -----------------------------------------------------
# Set-up FZF key bindings (CTRL R for fuzzy history finder)
# -----------------------------------------------------
command -v fzf >/dev/null && source <(fzf --zsh)

# zsh history
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory


zstyle :compinstall filename "$HOME/.zshrc"

fpath+=($HOME/.zsh/pure)

if [[ -d $HOME/.zsh/pure ]]; then autoload -U promptinit; promptinit; prompt pure
elif command -v starship >/dev/null; then eval "$(starship init zsh)"; fi

# -----------------------------------------------------
# ALIASES
# -----------------------------------------------------

# -----------------------------------------------------
# General
# -----------------------------------------------------
alias c='clear'
alias ff='fastfetch'
command -v eza >/dev/null && alias ls='eza -a --icons=always'
command -v eza >/dev/null && alias ll='eza -al --icons=always'
command -v eza >/dev/null && alias lt='eza -a --tree --level=1 --icons=always'
alias v='$EDITOR'
alias vim='$EDITOR'
alias wifi='nmtui'
# -----------------------------------------------------
# System
# -----------------------------------------------------


# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

