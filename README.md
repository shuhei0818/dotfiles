# Dotfiles

## Install
```bash
$ bash -c "$(curl -fsSL https://raw.githubusercontent.com/shuhei0818/dotfiles/main/scripts/download.sh)"
```

## Local Settings
`make deploy` copies templates to `~/.gitconfig.local` and `~/.zshrc.local` if they do not exist.

- `~/.gitconfig.local` — Git `user.name` and `user.email`
- `~/.zshrc.local` — Machine-specific environment variables and aliases

### Antigravity CLI
`make deploy-antigravity` (included in `make deploy`) symlinks `antigravity/statusline.sh` and merges `antigravity/settings.json` into `~/.gemini/antigravity-cli/settings.json` while preserving local `trustedWorkspaces`.

```bash
# Apply dotfiles settings (keeps local trustedWorkspaces)
$ make deploy-antigravity

# Pull local settings back into dotfiles (excludes trustedWorkspaces)
$ make update-antigravity
```

## Update
### Brewfile, VS Code extensions, and Antigravity CLI settings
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
