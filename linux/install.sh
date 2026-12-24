#!/usr/bin/env bash
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
packages=(
	bat btop ca-certificates curl eza fd-find fzf gh git git-delta jq ripgrep tmux vim wget zsh
	zsh-autosuggestions zsh-syntax-highlighting
)

as_root() {
	if [ "$(id -u)" -eq 0 ]; then "$@"; else sudo "$@"; fi
}

install_packages() {
	local available=() missing=() package
	as_root apt-get update -q
	for package in "${packages[@]}"; do
		if [ -n "$(apt-cache show "$package" 2>/dev/null)" ]; then
			available+=("$package")
		else
			missing+=("$package")
		fi
	done
	as_root env DEBIAN_FRONTEND=noninteractive apt-get install -yq "${available[@]}"
	if [ ${#missing[@]} -gt 0 ]; then
		echo "Warning: this distribution does not have these packages: ${missing[*]}"
	fi
}

link_debian_names() {
	mkdir -p "$HOME/.local/bin"
	[ ! -x /usr/bin/batcat ] || ln -sf /usr/bin/batcat "$HOME/.local/bin/bat"
	[ ! -x /usr/bin/fdfind ] || ln -sf /usr/bin/fdfind "$HOME/.local/bin/fd"
}

install_starship() {
	if command -v starship >/dev/null || [ -x "$HOME/.local/bin/starship" ]; then return; fi
	curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
}

install_uv_python() {
	local uv="$HOME/.local/bin/uv"
	if [ ! -x "$uv" ]; then
		curl -fsSL https://astral.sh/uv/install.sh |
			env UV_INSTALL_DIR="$HOME/.local/bin" UV_NO_MODIFY_PATH=1 sh
	fi
	"$uv" python install --default --preview-features python-install-default ||
		echo "Warning: uv did not replace the python3 in ~/.local/bin"
}

configure_git() {
	git config --global --replace-all include.path "$dir/gitconfig" 'linux/gitconfig$'
	git config --global core.excludesFile "$dir/gitignore"
}

configure_zsh() {
	local line="source \"$dir/zshrc\"" user zsh_path
	touch "$HOME/.zshrc"
	grep -qxF "$line" "$HOME/.zshrc" || printf '\n%s\n' "$line" >>"$HOME/.zshrc"

	user="$(id -un)"
	zsh_path="$(command -v zsh)"
	if [ "$(getent passwd "$user" | cut -d: -f7)" != "$zsh_path" ]; then
		as_root chsh -s "$zsh_path" "$user" ||
			echo "Warning: the default shell did not change. Run: chsh -s $zsh_path"
	fi
}

if ! command -v apt-get >/dev/null; then
	echo "Error: this script supports Debian and Ubuntu only. It did not find apt-get." >&2
	exit 1
fi

install_packages
link_debian_names
install_starship
install_uv_python
configure_git
configure_zsh

if ! git config --global user.email >/dev/null; then
	echo "Git has no identity. Run:"
	echo "  git config --global user.name <name>"
	echo "  git config --global user.email <email>"
fi
echo "The installation is complete. Run: exec zsh"
