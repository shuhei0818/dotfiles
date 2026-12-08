# Dotfiles

## Install
```bash
$ bash -c "$(curl -fsSL https://raw.githubusercontent.com/shuhei0818/dotfiles/main/scripts/download.sh)"
```

## Local Settings
`make deploy` copies templates to `~/.gitconfig.local` and `~/.zshrc.local` if they do not exist.

- `~/.gitconfig.local` — Git `user.name` and `user.email`
- `~/.zshrc.local` — Machine-specific environment variables and aliases

## Update
### Brewfile and VS Code extensions
```bash
$ make update
```

### Homebrew
```bash
$ brew update
$ brew outdated
$ brew outdated --cask
$ brew upgrade
$ brew upgrade --cask --greedy
```
