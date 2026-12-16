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
# 一括セットアップ: brew + Oh My Zsh + シンボリンク + VSCode + Claude Code + Orca
make install

# 個別実行
make brew      # Homebrew パッケージのインストール
make zsh       # Oh My Zsh のインストールと補完フォルダの権限調整
make link      # シンボリンクの作成
make vscode    # VSCode の設定・拡張機能セットアップ
make claude    # Claude Codeのセットアップ（MCPサーバー登録、skillのインストール）
make orca      # Orcaのskillとpluginのインストール
```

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
│   ├── zsh.sh            # Oh My Zsh のインストール、補完フォルダの権限調整
│   ├── symlink.sh        # シンボリンク作成
│   ├── vscode.sh         # VSCode セットアップ
│   ├── claude.sh         # Claude Codeセットアップ（MCPサーバー登録、skillのインストール）
│   └── orca.sh           # Orcaのskillとpluginのインストール
└── .github/workflows/    # CI
```
