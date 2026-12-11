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

ANTIGRAVITY_SOURCE_DIR   := antigravity
ANTIGRAVITY_SETTINGS     := $(ANTIGRAVITY_SOURCE_DIR)/settings.json
ANTIGRAVITY_STATUSLINE   := $(ANTIGRAVITY_SOURCE_DIR)/statusline.sh
ANTIGRAVITY_TARGET_DIR   := $(HOME)/.gemini/antigravity-cli

TEMPLATES_DIR         := templates

.PHONY: deploy deploy-dotfiles deploy-local deploy-vscode deploy-karabiner deploy-cmux deploy-ghostty deploy-peco deploy-antigravity \
	install install-brew install-vscode \
	update update-brew update-vscode update-antigravity

# Create symlinks to dotfiles.
deploy: deploy-dotfiles deploy-local deploy-vscode deploy-karabiner deploy-cmux deploy-ghostty deploy-peco deploy-antigravity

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

deploy-antigravity:
	@mkdir -p "$(ANTIGRAVITY_TARGET_DIR)"
	@ln -sfnv "$(abspath $(ANTIGRAVITY_STATUSLINE))" "$(ANTIGRAVITY_TARGET_DIR)/$(notdir $(ANTIGRAVITY_STATUSLINE))"
	@if [ -f "$(ANTIGRAVITY_TARGET_DIR)/settings.json" ] && command -v jq >/dev/null 2>&1; then \
		TMP_FILE="$$(mktemp)"; \
		if jq -s '.[1] + (.[0] | {trustedWorkspaces} | with_entries(select(.value != null)))' "$(ANTIGRAVITY_TARGET_DIR)/settings.json" "$(ANTIGRAVITY_SETTINGS)" > "$$TMP_FILE"; then \
			mv "$$TMP_FILE" "$(ANTIGRAVITY_TARGET_DIR)/settings.json"; \
			echo "Merged $(ANTIGRAVITY_SETTINGS) -> $(ANTIGRAVITY_TARGET_DIR)/settings.json"; \
		else \
			rm -f "$$TMP_FILE"; exit 1; \
		fi; \
	else \
		cp -v "$(ANTIGRAVITY_SETTINGS)" "$(ANTIGRAVITY_TARGET_DIR)/settings.json"; \
	fi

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

# Update Brewfile, vscode extensions, and antigravity settings.
update: update-brew update-vscode update-antigravity

update-brew:
	@brew bundle dump --force --file '$(BREW_FILE)'

update-vscode:
	@CODE_BIN="$$(command -v code 2>/dev/null || echo '/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code')"; \
	"$$CODE_BIN" --list-extensions > $(VSCODE_SOURCE_DIR)/extensions

update-antigravity:
	@if [ ! -f "$(ANTIGRAVITY_TARGET_DIR)/settings.json" ]; then \
		echo "Antigravity settings.json not found; skipping." >&2; \
	elif ! command -v jq >/dev/null 2>&1; then \
		echo "jq is required for update-antigravity." >&2; exit 1; \
	else \
		TMP_FILE="$$(mktemp)"; \
		if jq 'del(.trustedWorkspaces)' "$(ANTIGRAVITY_TARGET_DIR)/settings.json" > "$$TMP_FILE"; then \
			mv "$$TMP_FILE" "$(ANTIGRAVITY_SETTINGS)"; \
			echo "Updated $(ANTIGRAVITY_SETTINGS) (excluded trustedWorkspaces)"; \
		else \
			rm -f "$$TMP_FILE"; exit 1; \
		fi; \
	fi
