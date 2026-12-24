#!/usr/bin/env zsh

# Terminal.app configuration

source "$(dirname "${(%):-%N}")/../lib/utils.sh"
source "$(dirname "${(%):-%N}")/../lib/brew.sh"

install_terminal() {
    info "Installing Terminal configuration..."
    
    # Check if we're on macOS
    debug "Checking if running on macOS..."
    if ! is_macos; then
        warning "Terminal.app configuration is only available on macOS"
        return 0
    fi
    debug "macOS check passed"
    
    brew_install "font-hack-nerd-font" true

    # Install terminal profile
    debug "Setting up terminal profile..."
    setup_terminal_profile
    debug "Terminal profile setup completed"
    
    debug "terminal module completing..."
    success "Terminal configuration complete"
    debug "terminal module completed successfully"
}

setup_terminal_profile() {
    info "Setting up Terminal.app profile..."
    
    debug "Setting up terminal profile..."
    local profile_source="${DOTFILES_DIR}/configs/terminal/jiwidi.terminal"
    local profile_name="jiwidi"
    debug "Profile source: $profile_source"
    debug "DOTFILES_DIR: $DOTFILES_DIR"
    
    if [[ ! -f "$profile_source" ]]; then
        error "Terminal profile not found at $profile_source"
        return 1
    fi
    debug "Profile file found"
    
    if defaults export com.apple.Terminal - | plutil -extract "Window Settings.$profile_name" xml1 -o /dev/null - > /dev/null 2>&1; then
        info "Terminal profile '$profile_name' is already installed"
        return 0
    fi

    # Import the terminal profile
    info "Importing Terminal profile: $profile_name"
    open "$profile_source"
    
    # Wait a moment for Terminal to process the import
    sleep 2
    
    # Set as default profile
    if confirm "Set '$profile_name' as default Terminal profile?"; then
        info "Setting default Terminal profile..."
        
        # Use osascript to set the default profile
        osascript -e "
        tell application \"Terminal\"
            set default settings to settings set \"$profile_name\"
            set startup settings to settings set \"$profile_name\"
        end tell
        " 2>/dev/null || {
            warning "Could not set default profile automatically"
            info "Please manually set '$profile_name' as default in Terminal > Preferences > Profiles"
        }
        
        success "Terminal profile '$profile_name' set as default"
    else
        info "Terminal profile imported but not set as default"
        info "You can set it as default in Terminal > Preferences > Profiles"
    fi
    
    # Terminal behavior recommendations
    cat << 'EOF'

📋 Terminal Configuration Tips:
• The profile includes Dracula-inspired colors with Hack Nerd Font Mono
• The profile uses Option as the Meta key
• For best experience with modern terminal tools, ensure your Terminal supports:
  - 256 colors
  - True color (if available)
  - Unicode/UTF-8

EOF
}