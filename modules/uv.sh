#!/usr/bin/env zsh

source "$(dirname "${(%):-%N}")/../lib/utils.sh"
source "$(dirname "${(%):-%N}")/../lib/brew.sh"

install_uv() {
    has_command uv || brew_install "uv" || return 1
    uv python install --default --preview-features python-install-default ||
        warning "uv did not replace the python3 in ~/.local/bin"
}
