.PHONY: install brew zsh link vscode claude orca all

all: install

install: brew zsh link vscode claude orca

brew:
	@bash scripts/packages.sh

zsh:
	@bash scripts/zsh.sh

link:
	@bash scripts/symlink.sh

vscode:
	@bash scripts/vscode.sh

claude:
	@bash scripts/claude.sh

orca:
	@bash scripts/orca.sh
