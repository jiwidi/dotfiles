# Dotfiles

Dotfiles for macOS, Debian and Ubuntu.

```sh
curl -fsSL https://jaimefh.com/dotfiles/install.sh | sh
```

The script detects the platform and asks for confirmation. Then it clones this repository to `~/projects/github/dotfiles` and starts the installer for that platform. Add `-s -- -y` after `sh` to skip the confirmation. On macOS, `-y` also accepts all modules.

## Linux

All Linux files are in `linux/`. Linux and macOS share `configs/starship/starship.toml` and `configs/ghostty/config`. The Linux installer:

- installs packages with `apt-get`, and shows a warning for each package that the distribution does not have
- installs Starship, uv and the default Python of uv in `~/.local/bin`
- adds one `source` line to `~/.zshrc`, and does not change the rest of the file
- adds `include.path` and `core.excludesFile` to `~/.gitconfig`
- sets zsh as the default shell
- installs Ghostty if the computer has a desktop. If the distribution does not have the package, the installer uses the community package from [mkasberg/ghostty-ubuntu](https://github.com/mkasberg/ghostty-ubuntu)

GitHub Actions tests it in Ubuntu 24.04, Ubuntu 26.04, Debian 12 and Debian 13 containers on each push. To run the same test locally, run `linux/test.sh`. The test requires Docker. To test the macOS installer in a temporary home folder with stub commands, run `./test-macos.sh`.

The other sections of this file are for macOS.

## Features

This dotfiles setup includes configurations for:

- **🔍 fzf** - Fuzzy finder with Dracula theme
- **🪟 AeroSpace** - Tiling window manager with vi-like keybindings  
- **🐱 bat** - Better cat with syntax highlighting
- **📁 exa** - Better ls with colors and icons
- **🔎 fd** - Better find command
- **📝 Git** - Enhanced git configuration with delta and useful functions
- **👻 Ghostty** - Terminal
- **📊 htop** - System monitor with custom layout
- **🍺 Homebrew** - Enhanced brew wrapper with additional commands
- **🍎 macOS** - Comprehensive system defaults and optimizations
- **📊 SketchyBar** - Custom status bar with system info
- **⭐ Starship** - Cross-shell prompt with git integration
- **🛠 System** - Useful utility functions and shell improvements
- **🐍 uv** - Python manager, with its Python as the default `python3`
- **💻 Terminal** - Custom Terminal.app profile

## Installation

### Quick Install (All Components)

```bash
./install.sh
```

### Selective Install

Install specific components:

```bash
./install.sh git fzf starship
```

### Available Modules

```bash
./install.sh --help
```

## Structure

```
dotfiles/
├── install.sh              # Detects the platform and starts its installer
├── install-macos.sh        # macOS installer
├── linux/                  # Linux installer and configuration
├── lib/                    # Shared utilities
│   ├── utils.sh           # Common functions
│   └── brew.sh            # Homebrew management
├── configs/               # Configuration files
│   ├── aerospace/
│   ├── bat/
│   ├── git/
│   ├── htop/
│   ├── sketchybar/
│   ├── starship/
│   └── terminal/
├── scripts/               # Utility scripts
│   ├── system/           # System utility functions
│   └── macos/            # macOS-specific scripts
└── modules/              # Individual install modules
    ├── aerospace.sh
    ├── bat.sh
    ├── exa.sh
    ├── fd.sh
    ├── fzf.sh
    ├── git.sh
    ├── htop.sh
    ├── macos.sh
    ├── sketchybar.sh
    ├── starship.sh
    ├── system.sh
    ├── terminal.sh
    └── uv.sh
```

## Features

### Idempotent Installation
All install scripts are idempotent - safe to run multiple times without side effects.

### Backup Protection
Before the installer links a configuration file, it renames the existing file to `<file>.backup.<date>`.

### Shell Integration
The installer adds one `source` line to `~/.zshrc`. Put settings for one machine in `~/.zshrc`, not in this repository.

### macOS Optimized
Comprehensive macOS system defaults for better performance and usability.

## Key Shortcuts

### AeroSpace (Window Manager)
- `Alt+semicolon` - Service mode
- `Alt+h/j/k/l` - Focus windows (vi-style)
- `Alt+Shift+h/j/k/l` - Move windows
- `Alt+1-0` - Switch workspaces
- `Alt+Shift+1-0` - Move window to workspace
- `Alt+f` - Fullscreen
- `Alt+s/v` - Split horizontal/vertical

### Git Functions
- `cdr` - cd to git repository root
- `gpr` - Push and create pull request
- `gwf` - Switch branch with fzf
- `glog` - Pretty git log with graph

### System Functions
- `e [file/dir]` - Open in editor
- `mkc <dir>` - Create and cd to directory
- `myip` - Show external IP
- `ports <command>` - Port management utility
- `loadenv [file]` - Load environment from .env file

### Brew Functions
- `brew bump` - Update and upgrade all packages
- `brew cleanup-all` - Comprehensive cleanup
- `brewup` - Alias for brew bump
- `brewclean` - Alias for cleanup-all

## Requirements

- macOS (tested on macOS 14+)
- zsh (default shell on macOS)
- Homebrew (will be installed if missing)

## Customization

Each module is self-contained and can be customized independently. Configuration files are in the `configs/` directory and are symlinked to their proper locations.

## Uninstallation

To uninstall, remove the symlinked configurations:

```bash
# Remove symlinks (they point to files in this repo)
rm ~/.gitconfig.local ~/.git_functions ~/.fzf_config
rm -rf ~/.config/aerospace ~/.config/bat ~/.config/htop
rm -rf ~/.config/sketchybar ~/.config/starship

# Remove shell integrations
# Edit your ~/.zshrc to remove the sourced config files
```