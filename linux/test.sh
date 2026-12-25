#!/usr/bin/env bash
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$(mktemp -d)"
trap 'rm -rf "$repo"' EXIT
(cd "$dir" && git ls-files -z | tar --null -T - -cf -) | tar -xf - -C "$repo"
git -C "$repo" init -q -b master
git -C "$repo" add -A
git -C "$repo" -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false commit -qm test
chmod -R a+rX "$repo"

[ $# -gt 0 ] || set -- ubuntu:24.04 ubuntu:26.04 debian:12 debian:13

run_image() {
	local desktop=1
	[ "$1" != debian:12 ] || desktop=
	docker run --rm -i -e DESKTOP="$desktop" -v "$repo:/src:ro" "$1" bash -s <<'CONTAINER'
set -euo pipefail
trap 'echo "FAIL: line $LINENO"' ERR
export HOME=/root
cat >/etc/gitconfig <<'GIT'
[safe]
	directory = *
[url "/src"]
	insteadOf = https://github.com/jiwidi/dotfiles.git
GIT
if echo n | script -qec "sh /src/install.sh" /dev/null >/tmp/declined; then exit 1; fi
grep -q "Detected .* Install the Linux dotfiles" /tmp/declined
[ ! -e ~/.zshrc ]
if sh /src/install.sh </dev/null >/dev/null 2>&1; then exit 1; fi
if [ "$DESKTOP" ]; then
	mkdir -p /usr/share/wayland-sessions
	touch /usr/share/wayland-sessions/test.desktop
fi
echo 'export KEEP_ME=1' >~/.zshrc
snapshot() {
	find ~ \( -path "$HOME/.cache" -o -name .git \) -prune -o \( -type f -o -type l \) -print0 | sort -z |
		while IFS= read -r -d '' file; do
			echo "$file $(readlink "$file" || md5sum <"$file")"
		done
}
for run in 1 2; do
	sh -s -- -y </src/install.sh >/tmp/log 2>&1 || { tail -30 /tmp/log; exit 1; }
	snapshot >"/tmp/snapshot$run"
done
diff /tmp/snapshot1 /tmp/snapshot2
grep '^Warning: ' /tmp/log || true

[ "$(grep -c dotfiles/linux/zshrc ~/.zshrc)" = 1 ]
grep -q KEEP_ME ~/.zshrc
[ "$(git config --global --get-all include.path | wc -l)" = 1 ]
[ "$(git config --includes alias.co)" = checkout ]
[ "$(PATH="$HOME/.local/bin:$PATH" python3 -c "import pyexpat, ssl, sys; print(sys.base_prefix)" | grep -c /uv/python/)" = 1 ]
[ "$(getent passwd root | cut -d: -f7)" = "$(command -v zsh)" ]

if [ "$DESKTOP" ]; then
	ghostty --version | head -1
	ghostty +show-config --changes-only=false | grep '^shell-integration-features = .*,ssh-env'
else
	[ ! -e ~/.config/ghostty ]
	if command -v ghostty; then exit 1; fi
fi

cat >/tmp/check.zsh <<'ZSH'
(( $+commands[bat] && $+commands[fd] && $+commands[starship] && $+commands[uv] )) || echo "missing command" >&2
(( $+functions[starship_precmd] || $+functions[prompt_starship_precmd] )) || echo "no prompt" >&2
(( $+functions[_zsh_autosuggest_start] && $+functions[_zsh_highlight] )) || echo "no plugins" >&2
github dotfiles && [[ $PWD == */dotfiles ]] || echo "github failed" >&2
starship prompt >/dev/null
[[ $commands[python3] == $HOME/.local/bin/python3 ]] || echo "python3 is not from uv" >&2
echo done >/tmp/finished
ZSH
TERM=xterm-256color script -qec "zsh -ic 'source /tmp/check.zsh' 2>/tmp/errors" /dev/null >/dev/null </dev/null
[ -f /tmp/finished ]
[ ! -s /tmp/errors ] || { cat /tmp/errors; exit 1; }
echo "PASS"
CONTAINER
}

pids=()
for image in "$@"; do
	{ run_image "$image" 2>&1 | sed "s|^|$image: |"; } &
	pids+=($!)
done
status=0
for pid in "${pids[@]}"; do wait "$pid" || status=1; done
exit "$status"
