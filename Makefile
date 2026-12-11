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

ORCA_SOURCE_DIR          := orca
ORCA_SETTINGS            := $(ORCA_SOURCE_DIR)/settings.json
ORCA_PLUGINS_FILE        := $(ORCA_SOURCE_DIR)/plugins
ORCA_SYNC_SCRIPT         := scripts/orca-settings.py
ORCA_DEFAULT_PLUGINS     := stablyai.orca-github-vscode-theme|stablyai.orca-vscode-default-themes

TEMPLATES_DIR         := templates

.PHONY: deploy deploy-dotfiles deploy-local deploy-vscode deploy-karabiner deploy-cmux deploy-ghostty deploy-peco deploy-antigravity deploy-orca \
	install install-brew install-vscode install-orca \
	update update-brew update-vscode update-antigravity update-orca

# Create symlinks to dotfiles.
deploy: deploy-dotfiles deploy-local deploy-vscode deploy-karabiner deploy-cmux deploy-ghostty deploy-peco deploy-antigravity deploy-orca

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
		if jq -s '.[1] + (.[0] | {trustedWorkspaces, title} | with_entries(select(.value != null)))' "$(ANTIGRAVITY_TARGET_DIR)/settings.json" "$(ANTIGRAVITY_SETTINGS)" > "$$TMP_FILE"; then \
			mv "$$TMP_FILE" "$(ANTIGRAVITY_TARGET_DIR)/settings.json"; \
			echo "Merged $(ANTIGRAVITY_SETTINGS) -> $(ANTIGRAVITY_TARGET_DIR)/settings.json"; \
		else \
			rm -f "$$TMP_FILE"; exit 1; \
		fi; \
	else \
		cp -v "$(ANTIGRAVITY_SETTINGS)" "$(ANTIGRAVITY_TARGET_DIR)/settings.json"; \
	fi

deploy-orca:
	@python3 "$(ORCA_SYNC_SCRIPT)" "$(ORCA_SETTINGS)"

# Install brew packages, vscode extensions, and orca plugins.
install: install-brew install-vscode install-orca

install-brew:
	@brew bundle --file '$(BREW_FILE)'

install-vscode:
	@CODE_BIN="$$(command -v code 2>/dev/null || echo '/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code')"; \
	if [ -x "$$CODE_BIN" ]; then \
		for ext in $(VSCODE_EXTENSIONS); do "$$CODE_BIN" --install-extension "$$ext"; done; \
	else \
		echo "VS Code CLI not found; skipping extensions install." >&2; \
	fi

install-orca:
	@ORCA_BIN="$$(command -v orca 2>/dev/null || echo '/Applications/Orca.app/Contents/Resources/bin/orca')"; \
	if [ -x "$$ORCA_BIN" ] && [ -f "$(ORCA_PLUGINS_FILE)" ]; then \
		INSTALLED="$$("$$ORCA_BIN" plugin list 2>/dev/null | awk '{print $$1}')"; \
		while IFS= read -r plugin; do \
			[ -z "$$plugin" ] && continue; \
			case "$$plugin" in \#*) continue ;; esac; \
			if echo "$$INSTALLED" | grep -qx "$$plugin"; then \
				echo "Orca plugin already installed: $$plugin"; \
			else \
				"$$ORCA_BIN" plugin install "$$plugin"; \
			fi; \
		done < "$(ORCA_PLUGINS_FILE)"; \
	else \
		echo "Orca CLI not found; skipping plugins install." >&2; \
	fi

# Update Brewfile, vscode extensions, antigravity settings, and orca plugins.
update: update-brew update-vscode update-antigravity update-orca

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
		if jq 'del(.trustedWorkspaces, .title)' "$(ANTIGRAVITY_TARGET_DIR)/settings.json" > "$$TMP_FILE"; then \
			mv "$$TMP_FILE" "$(ANTIGRAVITY_SETTINGS)"; \
			echo "Updated $(ANTIGRAVITY_SETTINGS) (excluded trustedWorkspaces, title)"; \
		else \
			rm -f "$$TMP_FILE"; exit 1; \
		fi; \
	fi

update-orca:
	@ORCA_BIN="$$(command -v orca 2>/dev/null || echo '/Applications/Orca.app/Contents/Resources/bin/orca')"; \
	if [ -x "$$ORCA_BIN" ]; then \
		"$$ORCA_BIN" plugin list 2>/dev/null | awk '{print $$1}' | grep -Ev '^($(ORCA_DEFAULT_PLUGINS))$$' | sort -u > "$(ORCA_PLUGINS_FILE)"; \
		echo "Updated $(ORCA_PLUGINS_FILE)"; \
	else \
		echo "Orca CLI not found; skipping $(ORCA_PLUGINS_FILE) update." >&2; \
	fi
