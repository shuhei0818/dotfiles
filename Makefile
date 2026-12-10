SHELL=/bin/zsh

DOTFILES_EXCLUDES     := .DS_Store .git .gitmodules .gitignore .travis.yml
DOTFILES_TARGET       := $(wildcard .??*) bin
DOTFILES_DIR          := $(PWD)
DOTFILES_FILES        := $(filter-out $(DOTFILES_EXCLUDES), $(DOTFILES_TARGET))

VSCODE_SOURCE_DIR     := vscode
VSCODE_TARGET_DIR     := ~/Library/Application\ Support/Code/User
VSCODE_SUFFIX         := .json
VSCODE_SETTING_FILES  := $(wildcard $(VSCODE_SOURCE_DIR)/*$(VSCODE_SUFFIX))
VSCODE_EXTENSIONS     := $(shell cat $(VSCODE_SOURCE_DIR)/extensions)

BREW_SOURCE_DIR       := brew
BREW_FILE             := $(BREW_SOURCE_DIR)/Brewfile

KARABINER_SOURCE_DIR  := karabiner
KARABINER_FILE        := $(KARABINER_SOURCE_DIR)/karabiner.json
KARABINER_TARGET_DIR  := ~/.config/karabiner

CMUX_SOURCE_DIR       := cmux
CMUX_FILE             := $(CMUX_SOURCE_DIR)/cmux.json
CMUX_TARGET_DIR       := ~/.config/cmux

GHOSTTY_SOURCE_DIR    := ghostty
GHOSTTY_FILE          := $(GHOSTTY_SOURCE_DIR)/config
GHOSTTY_TARGET_DIR    := ~/.config/ghostty

PECO_SOURCE_DIR       := peco
PECO_FILE             := $(PECO_SOURCE_DIR)/config.json
PECO_TARGET_DIR       := ~/.config/peco

TEMPLATES_DIR         := templates

.PHONY: deploy deploy-dotfiles deploy-local deploy-vscode deploy-karabiner deploy-cmux deploy-ghostty deploy-peco \
	install install-brew install-vscode \
	update update-brew update-vscode

# Create symlinks to dotfiles.
deploy: deploy-dotfiles deploy-local deploy-vscode deploy-karabiner deploy-cmux deploy-ghostty deploy-peco

deploy-dotfiles:
	@$(foreach val, $(DOTFILES_FILES), ln -sfnv $(abspath $(val)) $(HOME)/$(val);)

deploy-local:
	@if [ ! -f "$(HOME)/.gitconfig.local" ]; then cp -v "$(TEMPLATES_DIR)/gitconfig.local" "$(HOME)/.gitconfig.local"; fi
	@if [ ! -f "$(HOME)/.zshrc.local" ]; then cp -v "$(TEMPLATES_DIR)/zshrc.local" "$(HOME)/.zshrc.local"; fi

deploy-vscode:
	@mkdir -p $(VSCODE_TARGET_DIR)
	@$(foreach val, $(VSCODE_SETTING_FILES), ln -sfnv $(abspath $(val)) $(VSCODE_TARGET_DIR)/$(notdir $(val));)

deploy-karabiner:
	@mkdir -p $(KARABINER_TARGET_DIR)
	@ln -sfnv $(abspath $(KARABINER_FILE)) $(KARABINER_TARGET_DIR)/$(notdir $(KARABINER_FILE))

deploy-cmux:
	@mkdir -p $(CMUX_TARGET_DIR)
	@ln -sfnv $(abspath $(CMUX_FILE)) $(CMUX_TARGET_DIR)/$(notdir $(CMUX_FILE))

deploy-ghostty:
	@mkdir -p $(GHOSTTY_TARGET_DIR)
	@ln -sfnv $(abspath $(GHOSTTY_FILE)) $(GHOSTTY_TARGET_DIR)/$(notdir $(GHOSTTY_FILE))

deploy-peco:
	@mkdir -p $(PECO_TARGET_DIR)
	@ln -sfnv $(abspath $(PECO_FILE)) $(PECO_TARGET_DIR)/$(notdir $(PECO_FILE))

# Install brew packages and vscode extensions.
install: install-brew install-vscode

install-brew:
	@brew bundle --file '$(BREW_FILE)'

install-vscode:
	@CODE_BIN="$$(command -v code 2>/dev/null || echo '/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code')"; \
	if [ -x "$$CODE_BIN" ]; then \
		for ext in $(VSCODE_EXTENSIONS); do "$$CODE_BIN" --install-extension "$$ext"; done; \
	else \
		echo "VS Code CLI not found; skipping extensions install." >&2; \
	fi

# Update Brewfile and vscode extensions.
update: update-brew update-vscode

update-brew:
	@brew bundle dump --force --file '$(BREW_FILE)'

update-vscode:
	@CODE_BIN="$$(command -v code 2>/dev/null || echo '/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code')"; \
	"$$CODE_BIN" --list-extensions > $(VSCODE_SOURCE_DIR)/extensions
