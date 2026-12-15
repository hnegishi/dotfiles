.PHONY: install brew link vscode claude orca all

all: install

install: brew link vscode claude orca

brew:
	@bash scripts/packages.sh

link:
	@bash scripts/symlink.sh

vscode:
	@bash scripts/vscode.sh

claude:
	@bash scripts/claude.sh

orca:
	@bash scripts/orca.sh
