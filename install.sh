#!/bin/sh
set -eu

confirm_platform() {
	[ -z "${DOTFILES_CONFIRMED:-}" ] || return 0
	for arg in "$@"; do
		case "$arg" in -y | --yes | -h | --help) return 0 ;; esac
	done
	if ! (: </dev/tty) 2>/dev/null; then
		echo "Error: there is no terminal for the confirmation. Use -y to continue without it." >&2
		exit 1
	fi
	printf 'Detected %s. Install the %s dotfiles? [y/N] ' "$1" "$platform" >/dev/tty
	read -r answer </dev/tty
	case "$answer" in
	y | Y | yes) ;;
	*)
		echo "The installation stopped. Nothing changed."
		exit 1
		;;
	esac
}

install_git() {
	if [ "$platform" = macOS ] && ! xcode-select -p >/dev/null 2>&1; then
		echo "Git requires the Command Line Tools. The Homebrew installer installs them."
		homebrew="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
		if (: </dev/tty) 2>/dev/null; then
			/bin/bash -c "$homebrew" </dev/tty
		else
			NONINTERACTIVE=1 /bin/bash -c "$homebrew"
		fi
	fi
	! command -v git >/dev/null || return 0
	if ! command -v apt-get >/dev/null; then
		echo "Error: git is not installed. Install git, then run this script again." >&2
		exit 1
	fi
	sudo=sudo
	[ "$(id -u)" -ne 0 ] || sudo=
	$sudo apt-get update -q
	$sudo apt-get install -yq ca-certificates git
}

run() {
	if (: </dev/tty) 2>/dev/null; then exec "$@" </dev/tty; fi
	exec "$@"
}

main() {
	case "$(uname -s)" in
	Darwin)
		platform=macOS
		name="macOS $(sw_vers -productVersion)"
		;;
	Linux)
		platform=Linux
		name="$(. /etc/os-release && echo "$PRETTY_NAME")"
		;;
	*)
		echo "Error: this script supports macOS and Linux only." >&2
		exit 1
		;;
	esac
	confirm_platform "$name" "$@"
	export DOTFILES_CONFIRMED=1

	dir="$(cd "$(dirname "$0")" && pwd)"
	if [ ! -f "$dir/install-macos.sh" ]; then
		install_git
		dir="$HOME/projects/github/dotfiles"
		if [ -e "$dir/.git" ]; then
			git -C "$dir" pull --ff-only
		else
			git clone https://github.com/jiwidi/dotfiles.git "$dir"
		fi
		run sh "$dir/install.sh" "$@"
	fi

	case "$platform" in
	macOS) run zsh "$dir/install-macos.sh" "$@" ;;
	Linux) run bash "$dir/linux/install.sh" ;;
	esac
}

main "$@"
