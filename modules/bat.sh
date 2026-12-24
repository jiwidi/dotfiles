#!/usr/bin/env zsh

# bat (better cat) configuration - optimized

source "$(dirname "${(%):-%N}")/../lib/utils.sh"
source "$(dirname "${(%):-%N}")/../lib/brew.sh"

install_bat() {
    info "Installing bat..."
    brew_install "bat"
    
    create_symlink "$DOTFILES_DIR/configs/bat/config" "${HOME}/.config/bat/config"
    
    success "bat installed and configured"
}