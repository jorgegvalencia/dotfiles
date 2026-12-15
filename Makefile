.PHONY: install link brew agents gemini vscode macos update help

help:
	@echo "Available commands:"
	@echo "  make install  - Install everything"
	@echo "  make link     - Create symlinks only"
	@echo "  make brew     - Install Homebrew packages only"
	@echo "  make agents   - Link agent skills for all providers"
	@echo "  make gemini   - Setup Gemini-CLI only"
	@echo "  make vscode   - Setup VSCode only"
	@echo "  make macos    - Configure macOS system preferences"
	@echo "  make update   - Export current configs to this repo"

install:
	./install.sh

link:
	./scripts/link.sh

brew:
	./scripts/brew.sh

agents:
	./scripts/agents.sh

gemini:
	./scripts/gemini.sh

vscode:
	./scripts/vscode.sh

macos:
	./scripts/macos.sh

update:
	@echo "Updating Brewfile..."
	brew bundle dump --file=Brewfile --force
	@echo "Updating VSCode extensions..."
	code --list-extensions | grep -v "^vscjava\." > vscode/extensions.txt
	@echo "Done! Review changes with: git diff"