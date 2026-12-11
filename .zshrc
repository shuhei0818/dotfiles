# Path
typeset -U path PATH
path=(
  /opt/homebrew/bin(N-/)
  /opt/homebrew/sbin(N-/)
  $HOME/.rd/bin(N-/)
  $HOME/.local/bin(N-/)
  $HOME/bin(N-/)
  /usr/local/bin(N-/)
  /usr/local/sbin(N-/)
  /usr/bin
  /usr/sbin
  /bin
  /sbin
)

# History
HISTFILE=$HOME/.zsh-history
HISTSIZE=100000
SAVEHIST=1000000
setopt inc_append_history
setopt share_history

# Prefix history search with Up/Down arrows
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search
bindkey "^[OA" up-line-or-beginning-search
bindkey "^[OB" down-line-or-beginning-search

# Aliases
alias ls="ls -GF"
alias la="ls -a"
alias ll="ls -l"
alias lla="ls -la"
alias rm="rm -i"
alias relogin='exec $SHELL -l'

# zsh-autosuggestions
if type brew &>/dev/null; then
  BREW_PREFIX=$(brew --prefix)
  [ -f "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ] && \
    source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

# peco + ghq
if [ -f "$HOME/bin/pecofunc" ]; then
  source "$HOME/bin/pecofunc"
  alias ghd=peco-ghq-cd
  alias ghv=peco-ghq-code
  alias ghw=peco-ghq-gh
  alias ghopen=gh-open
  alias ghopen-chrome=gh-open-chrome
fi

# Prompt (Starship)
if command -v starship &>/dev/null; then
  eval "$(starship init zsh)"
fi

# Orca
if [[ "$TERM_PROGRAM" == "Orca" ]] && [[ -x "${ORCA_CLI_BIN_DIR}/orca" ]]; then
  path=("$ORCA_CLI_BIN_DIR" $path)
  export GH_BROWSER="${ORCA_CLI_BIN_DIR}/orca tab create --focus --split right --url"
fi

# Local overrides (company/machine specific settings)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
