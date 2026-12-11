# dotfiles

macOS development environment managed via `Makefile`.

## Setup

### 1. Bootstrap
```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/shuhei0818/dotfiles/main/scripts/download.sh)"
```
Downloads `~/dotfiles`, installs Homebrew, runs `make install` (Brewfile, VS Code extensions, Orca plugins), and runs `make deploy` (symlinks and local config templates).

### 2. Configure local settings
```bash
git config --file ~/.gitconfig.local user.name "Your Name"
git config --file ~/.gitconfig.local user.email "you@example.com"
```
Optionally add machine-specific environment variables or aliases to `~/.zshrc.local`.

### 3. Apply Orca settings
Launch Orca once and quit so it initializes `profile-state.db`, then run:
```bash
cd ~/dotfiles
make install-orca deploy-orca
```

---

## Usage

### Dotfiles
```bash
make install  # Install packages, VS Code extensions, and Orca plugins
make deploy   # Apply dotfiles (symlinks, Antigravity, Orca)
make update   # Export current setup back to dotfiles
```

### Homebrew
```bash
brew update
brew outdated && brew outdated --cask
brew upgrade && brew upgrade --cask --greedy
```
