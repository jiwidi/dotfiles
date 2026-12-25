#!/usr/bin/env bash
set -euo pipefail

dir="$(cd "$(dirname "$0")" && pwd)"
tmp="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/home/.config/bat" "$tmp/bin"

for name in brew chsh dscl killall open osascript sketchybar sudo uv; do
	printf '#!/bin/sh\necho "%s $*" >>"%s/calls"\n' "$name" "$tmp" >"$tmp/bin/$name"
	chmod +x "$tmp/bin/$name"
done
cat >"$tmp/bin/defaults" <<'STUB'
#!/bin/sh
echo '<?xml version="1.0"?><plist version="1.0"><dict><key>Window Settings</key><dict><key>jiwidi</key><dict/></dict></dict></plist>'
STUB
chmod +x "$tmp/bin/defaults"

export TMPDIR="$tmp" TMPPREFIX="$tmp/zsh" HOME="$tmp/home" PATH="$tmp/bin:/usr/bin:/bin:/usr/sbin:/sbin"
echo mine >"$HOME/.inputrc"
printf mine >"$HOME/.zshrc"
echo mine >"$HOME/.config/bat/config"
git config --global include.path "~/other"

snapshot() {
	find "$HOME" \( -type f -o -type l \) -print | sort | while IFS= read -r file; do
		echo "$file $(readlink "$file" || md5 -q "$file")"
	done
}

rules="(version 1)(allow default)(deny file-write*)(allow file-write* (subpath \"$tmp\") (subpath \"/dev\"))"
for run in 1 2; do
	sandbox-exec -p "$rules" "$dir/install.sh" -y </dev/null >"$tmp/log$run" 2>&1 || { cat "$tmp/log$run"; exit 1; }
	if grep -E '✗|not found|denied|not permitted' "$tmp/log$run"; then exit 1; fi
	snapshot >"$tmp/snapshot$run"
done

diff "$tmp/snapshot1" "$tmp/snapshot2"
[ "$HOME/.config/ghostty/config" -ef "$dir/configs/ghostty/config" ]
for file in .inputrc .config/bat/config; do
	[ -L "$HOME/$file" ]
	[ "$(cat "$HOME/$file".backup.*)" = mine ]
done
[ ! -L "$HOME/.zshrc" ]
[ "$(cat "$HOME/.zshrc")" = "mine
source \"$dir/configs/shell/zshrc\"" ]
[ "$(git config --global --get-all include.path | sort | tr '\n' ' ')" = "~/.gitconfig.local ~/other " ]
if grep '^open ' "$tmp/calls"; then exit 1; fi

rm "$HOME/.zshrc"
ln -s "$dir/configs/shell/zshrc" "$HOME/.zshrc"
before="$(md5 -q "$dir/configs/shell/zshrc")"
sandbox-exec -p "$rules" "$dir/install.sh" -y system </dev/null >"$tmp/log3" 2>&1
[ ! -L "$HOME/.zshrc" ]
[ "$(cat "$HOME/.zshrc")" = "source \"$dir/configs/shell/zshrc\"" ]
[ "$(md5 -q "$dir/configs/shell/zshrc")" = "$before" ]
echo "macOS: PASS"
