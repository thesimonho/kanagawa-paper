#!/usr/bin/env bash
# Open Neovim, VS Code, and Zed against this checkout's build output, with one
# watcher rebuilding all targets. Neovim runs in the foreground; closing it
# stops the watcher. VS Code and Zed stay open.
set -euo pipefail

theme="${1:-ink}"
case "$theme" in
ink) label="Kanagawa Paper Ink" ;;
canvas) label="Kanagawa Paper Canvas" ;;
*)
	echo "usage: mise run dev [ink|canvas]" >&2
	exit 2
	;;
esac

root="${MISE_CONFIG_ROOT:-$(git rev-parse --show-toplevel)}"
cd "$root"
state="$root/.dev"
log="$state/watch.log"
mkdir -p "$state/vscode/User"
: >"$log"

node --import tsx scripts/build/watch.ts all >"$log" 2>&1 &
watcher=$!
trap 'kill "$watcher" 2>/dev/null; wait "$watcher" 2>/dev/null || true' EXIT

echo "Building all targets (log: $log)..."
until grep -q '^\[build\] ready$' "$log"; do
	if grep -q '^\[build\] failed' "$log" || ! kill -0 "$watcher" 2>/dev/null; then
		cat "$log" >&2
		exit 1
	fi
	sleep 0.5
done

# VS Code: isolated profile so the marketplace copy and personal settings do
# not interfere. Only the theme key is set; other profile edits persist.
settings="$state/vscode/User/settings.json"
node -e '
const fs = require("node:fs");
const [file, theme] = process.argv.slice(1);
let settings = {};
try { settings = JSON.parse(fs.readFileSync(file, "utf8")); } catch {}
settings["workbench.colorTheme"] = theme;
settings["workbench.startupEditor"] ??= "none";
settings["security.workspace.trust.enabled"] ??= false;
fs.writeFileSync(file, JSON.stringify(settings, null, 2) + "\n");
' "$settings" "$label"
if command -v code >/dev/null; then
	code --new-window \
		--user-data-dir "$state/vscode" \
		--extensions-dir "$state/vscode/extensions" \
		--extensionDevelopmentPath="$root/dist/vscode" \
		"$root" >/dev/null 2>&1 &
else
	echo "VS Code: 'code' not found; skipped." >&2
fi

# Zed: uses the dev extension installed from dist/zed. The theme is selected
# in Zed's own settings, so it is not changed here.
zed_cmd=()
zed_data="${XDG_DATA_HOME:-$HOME/.local/share}/zed"
if command -v zed >/dev/null; then
	zed_cmd=(zed)
elif command -v zeditor >/dev/null; then
	zed_cmd=(zeditor)
elif flatpak info dev.zed.Zed >/dev/null 2>&1; then
	zed_cmd=(flatpak run dev.zed.Zed)
	zed_data="$HOME/.var/app/dev.zed.Zed/data/zed"
fi
if ((${#zed_cmd[@]})); then
	link="$zed_data/extensions/installed/kanagawa-paper-theme"
	if [[ "$(readlink -f "$link" 2>/dev/null)" != "$(readlink -f "$root/dist/zed")" ]]; then
		echo "Zed: dev extension is not installed from $root/dist/zed." >&2
		echo "     Use 'Install Dev Extension' in Zed and select that directory." >&2
	fi
	setsid "${zed_cmd[@]}" "$root" >/dev/null 2>&1 </dev/null &
	echo "Zed: select '$label' with the theme selector if it is not active."
else
	echo "Zed: not found; skipped." >&2
fi

echo "After a rebuild: Neovim reloads itself; run 'Developer: Reload Window' in VS Code; run 'zed: reload extensions' in Zed."
KANAGAWA_PAPER_THEME="$theme" nvim
