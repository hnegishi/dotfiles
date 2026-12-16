#!/bin/bash

set -eu

GREEN='\033[0;32m'
NC='\033[0m'

# compinitの「insecure directories」警告を防ぐ
chmod g-w "$(brew --prefix)/share"

if [ ! -f "$HOME/.oh-my-zsh/oh-my-zsh.sh" ]; then
  printf "Installing Oh My Zsh...\n"
  # --keep-zshrc: ~/.zshrcのリンクを雛形で上書きさせない
  installer=$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)
  sh -c "$installer" "" --unattended --keep-zshrc
else
  printf "Oh My Zsh is already installed.\n"
fi

printf "${GREEN}Zsh setup complete.${NC}\n"
