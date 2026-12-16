#!/bin/bash

set -u

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
DOT_DIRECTORY=$(cd "$SCRIPT_DIR/.." && pwd)

GREEN='\033[0;32m'
NC='\033[0m'

brew_install() {
  printf "Installing packages...\n"
  bash "$SCRIPT_DIR/packages.sh"
  printf "${GREEN}Packages installed successfully.${NC}\n"
}

setup_zsh() {
  bash "$SCRIPT_DIR/zsh.sh"
}

setup_symlinks() {
  bash "$SCRIPT_DIR/symlink.sh"
}

main() {
  brew_install
  setup_zsh
  setup_symlinks
  printf "${GREEN}Setup complete. Open a new terminal to apply the zsh configuration.${NC}\n"
}

main "$@"
