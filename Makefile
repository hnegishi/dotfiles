.PHONY: install brew link vscode claude orca orca-backup orca-restore all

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

# installには含めない。復元は今のOrcaの状態を置き換えるので、必要なときに手で実行する
orca-backup:
	@bash scripts/orca-state.sh backup

orca-restore:
	@bash scripts/orca-state.sh restore "$(BACKUP)"
