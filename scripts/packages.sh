#!/bin/sh

brew update
brew upgrade
# tap付きの名前で指定すると、brew installがtapの追加と信頼（brew trust）を自動で行う
brew install git the_silver_searcher ctags jq wget gnupg \
peco zsh-completions zsh-autocomplete zsh-syntax-highlighting zsh-autosuggestions \
autoconf openssl@3 zstd \
uv \
yarn \
asdf rbenv tfenv direnv \
gitleaks gh \
awscli vercel mysql-client@8.0 parquet-cli \
ffmpeg vhs scrcpy terminal-notifier \
fujiwara/tap/ecsta getsentry/tools/sentry

brew install --cask \
  google-chrome slack spotify \
  visual-studio-code \
  warp ghostty iterm2 \
  tableplus sequel-ace medis \
  docker-desktop postman ngrok \
  android-platform-tools \
  stablyai/orca/orca

# Claude Code (native install - auto-updates)
curl -fsSL https://claude.ai/install.sh | bash

# Node.js via asdf
asdf plugin add nodejs || true
asdf install nodejs latest
asdf set -u nodejs latest
# 初回は.zshrcが未反映でshimsがPATHに無いため、ここで通す
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"

# typescript-lspプラグインの前提 (typescript-language-server)
npm install -g typescript-language-server typescript
asdf reshim nodejs

# Codex CLI (native install)
curl -fsSL https://chatgpt.com/codex/install.sh | sh

# TODO: rcmでdotfilesを管理する
# brew install rcm
