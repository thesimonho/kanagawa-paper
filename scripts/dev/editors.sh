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
pids=("$watcher")
zed_theme=""
cleanup() {
	kill "${pids[@]}" 2>/dev/null || true
	wait "${pids[@]}" 2>/dev/null || true
	[[ -z "$zed_theme" ]] || rm -f "$zed_theme"
}
trap cleanup EXIT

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
# Zed: the theme is selected in Zed's own settings, so it is not changed here.
zed_cmd=()
zed_config="${XDG_CONFIG_HOME:-$HOME/.config}/zed"
if command -v zed >/dev/null; then
	zed_cmd=(zed)
elif command -v zeditor >/dev/null; then
	zed_cmd=(zeditor)
elif command -v flatpak >/dev/null && flatpak info dev.zed.Zed >/dev/null 2>&1; then
	zed_cmd=(flatpak run dev.zed.Zed)
	zed_config="$HOME/.var/app/dev.zed.Zed/config/zed"
fi
if ((${#zed_cmd[@]})); then
	zed_theme="$zed_config/themes/kanagawa-paper-dev.json"
fi

# Copy the build where VS Code and Zed watch for theme changes, then keep
# copying after each rebuild (see sync.ts). It stops with this script.
vscode_extension="$state/vscode-extension"
sync_args=(--root "$root" --log "$log" --vscode "$vscode_extension")
[[ -n "$zed_theme" ]] && sync_args+=(--zed "$zed_theme")
node --import tsx scripts/dev/sync.ts "${sync_args[@]}" --once
node --import tsx scripts/dev/sync.ts "${sync_args[@]}" &
pids+=($!)

if command -v code >/dev/null; then
	code --new-window \
		--user-data-dir "$state/vscode" \
		--extensions-dir "$state/vscode/extensions" \
		--extensionDevelopmentPath="$vscode_extension" \
		"$root" >/dev/null 2>&1 &
else
	echo "VS Code: 'code' not found; skipped." >&2
fi

if [[ -n "$zed_theme" ]]; then
	# Detach Zed so it stays open after this script ends.
	if command -v setsid >/dev/null; then
		setsid "${zed_cmd[@]}" "$root" >/dev/null 2>&1 </dev/null &
	else
		nohup "${zed_cmd[@]}" "$root" >/dev/null 2>&1 </dev/null &
	fi
	echo "Zed: select '$label (dev)' with the theme selector if it is not active."
else
	echo "Zed: not found; skipped." >&2
fi

echo "After a rebuild, all three editors update by themselves."
KANAGAWA_PAPER_THEME="$theme" nvim
