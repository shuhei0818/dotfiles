# Path
typeset -U path PATH
path=(
  /opt/homebrew/bin(N-/)
  /opt/homebrew/sbin(N-/)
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

# Aliases
alias ls="ls -GF"
alias la="ls -a"
alias ll="ls -l"
alias lla="ls -la"
alias rm="rm -i"
alias relogin='exec $SHELL -l'

# peco + ghq
if [ -f "$HOME/bin/pecofunc" ]; then
  source "$HOME/bin/pecofunc"
  alias ghd=peco-ghq-cd
  alias ghv=peco-ghq-code
  alias ghw=peco-ghq-gh
fi

# Local overrides (company/machine specific settings)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
