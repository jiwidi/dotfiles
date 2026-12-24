#!/usr/bin/env zsh

# fzf (fuzzy finder) configuration - optimized

source "$(dirname "${(%):-%N}")/../lib/utils.sh"
source "$(dirname "${(%):-%N}")/../lib/brew.sh"

install_fzf() {
    info "Installing fzf..."
    brew_install "fzf"
    
    success "fzf installed and configured"
}