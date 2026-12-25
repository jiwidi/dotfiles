#!/usr/bin/env zsh

source "$(dirname "${(%):-%N}")/../lib/utils.sh"
source "$(dirname "${(%):-%N}")/../lib/brew.sh"

install_ghostty() {
    brew_install "ghostty" true || return 1
    create_symlink "$DOTFILES_DIR/configs/ghostty/config" "${HOME}/.config/ghostty/config"
}
