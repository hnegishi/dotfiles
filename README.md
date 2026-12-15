# dotfiles

## セットアップ

Homebrew をインストール:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

git をインストールし、[GitHub に SSH 接続](https://docs.github.com/ja/authentication/connecting-to-github-with-ssh)を設定:

```bash
brew install git
```

このリポジトリをクローン:

```bash
git clone git@github.com:hnegishi/dotfiles.git
cd dotfiles
```

## 使い方

```bash
# 一括セットアップ: brew + シンボリンク + VSCode + Claude Code + Orca
make install

# 個別実行
make brew      # Homebrew パッケージのインストール
make link      # シンボリンクの作成
make vscode    # VSCode の設定・拡張機能セットアップ
make claude    # Claude Codeのセットアップ（MCPサーバー登録、skillのインストール）
make orca      # Orcaのskillとpluginのインストール

# Orcaの状態のバックアップと復元（installには含まれない）
make orca-backup                   # Google Driveにバックアップを1つ作る
make orca-restore                  # 最新のバックアップを復元する
make orca-restore BACKUP=<dir>     # 指定したバックアップを復元する
```

## Orcaの状態を別のPCに移す

Orcaの設定、automations、botはSQLiteに保存されていて書き出しのCLIが無いため、DBごとGoogle Driveにバックアップして復元する（`scripts/orca-state.sh`）。Orcaの内部形式に頼る非公式なやり方である。

バックアップ先は、Google Drive for desktopの同期フォルダにある`orca-backup/`。Google Driveのアカウントが1つだけなら自動で見つける。別の場所を使う場合は`ORCA_BACKUP_DIR`で指定する。

新しいPCでの手順:

1. `make install`のあと、Google Drive for desktopにログインし、バックアップが同期されるのを待つ
2. Orcaを一度起動してログインし、完全に終了する
3. `make orca-restore`を実行する
4. Orcaを起動し、Slackなどのコネクタとエージェントのアカウントにログインし直す（ログイン情報はDBに入っていないため）
5. リポジトリを元のPCと同じパスにcloneする

## ディレクトリ構成

```
dotfiles/
├── Makefile              # エントリポイント
├── config/               # シンボリンク対象の設定ファイル
│   └── zsh/.zshrc
├── apps/                 # アプリ固有の設定
│   ├── claude/         # settings.json (シンボリンク)、mcp.json (MCP定義)、skills/ (シンボリンク)
│   ├── vscode/
│   └── chrome/
├── scripts/              # セットアップスクリプト
│   ├── install.sh        # フルセットアップ (brew + oh-my-zsh + シンボリンク)
│   ├── packages.sh       # Homebrew パッケージ
│   ├── symlink.sh        # シンボリンク作成
│   ├── vscode.sh         # VSCode セットアップ
│   ├── claude.sh         # Claude Codeセットアップ（MCPサーバー登録、skillのインストール）
│   ├── orca.sh           # Orcaのskillとpluginのインストール
│   └── orca-state.sh     # Orcaの状態のバックアップと復元
└── .github/workflows/    # CI
```
