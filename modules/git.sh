#!/usr/bin/env zsh

# Optimized Git configuration and functions

source "$(dirname "${(%):-%N}")/../lib/utils.sh"
source "$(dirname "${(%):-%N}")/../lib/brew.sh"

install_git() {
    info "Installing Git configuration..."
    
    # Install git and related tools
    brew_install "git"
    brew_install "git-delta"
    brew_install "gh"  # GitHub CLI
    
    # Set up git configuration
    setup_git_config
    
    success "Git configuration complete"
}

setup_git_config() {
    info "Setting up Git configuration..."
    
    # Link configuration files directly from dotfiles
    local git_config_source="$DOTFILES_DIR/configs/git/gitconfig"
    local gitignore_source="$DOTFILES_DIR/configs/git/gitignore_global"
    
    create_symlink "$git_config_source" "${HOME}/.gitconfig.local"
    create_symlink "$gitignore_source" "${HOME}/.gitignore_global"
    
    # Include local config in main gitconfig
    git config --global --replace-all include.path "~/.gitconfig.local" '^~/\.gitconfig\.local$'

    if [[ -z "$(git config --global user.email)" ]]; then
        warning "Git has no identity. Run:"
        info "  git config --global user.name <name>"
        info "  git config --global user.email <email>"
    fi
    
    success "Git configuration files linked"
}