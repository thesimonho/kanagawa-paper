// Copies each build into the places where VS Code and Zed watch for theme
// changes, so both editors update without a reload. Used by editors.sh.
//
//   sync.ts --root <repo> --log <watch.log> --vscode <dir> [--zed <file>] [--once]
//
// VS Code watches the active theme file of a development extension, but the
// build replaces dist/vscode as a whole directory, which breaks that watch. So
// VS Code loads a stable copy whose files are overwritten in place.
//
// Zed reloads an extension only when its manifest changes, but it watches its
// user themes directory. So the Zed theme is copied there with " (dev)" names,
// and removed again on exit.
import {
  closeSync,
  mkdirSync,
  openSync,
  readFileSync,
  readSync,
  readdirSync,
  renameSync,
  rmSync,
  statSync,
  unwatchFile,
  watchFile,
  writeFileSync,
} from "node:fs";
import { join } from "node:path";
import { parseArgs } from "node:util";

const { values } = parseArgs({
  options: {
    root: { type: "string" },
    log: { type: "string" },
    vscode: { type: "string" },
    zed: { type: "string" },
    once: { type: "boolean", default: false },
  },
});
const { root, log, vscode, zed, once } = values;
if (!root || !log || !vscode) {
  console.error(
    "usage: sync.ts --root <repo> --log <file> --vscode <dir> [--zed <file>] [--once]",
  );
  process.exit(2);
}

// Write in place (same file, new content) so file watchers see a change.
function copyInPlace(source: string, target: string) {
  mkdirSync(target, { recursive: true });
  for (const entry of readdirSync(source, { withFileTypes: true })) {
    const from = join(source, entry.name);
    const to = join(target, entry.name);
    if (entry.isDirectory()) copyInPlace(from, to);
    else if (entry.isFile()) {
      const content = readFileSync(from);
      let current: Buffer | undefined;
      try {
        current = readFileSync(to);
      } catch {}
      if (!current?.equals(content)) writeFileSync(to, content);
    }
  }
}

function syncZed(target: string) {
  const family = JSON.parse(
    readFileSync(join(root!, "dist/zed/themes/kanagawa-paper.json"), "utf8"),
  ) as { name: string; themes: { name: string }[] };
  family.name += " (dev)";
  for (const theme of family.themes) theme.name += " (dev)";
  mkdirSync(join(target, ".."), { recursive: true });
  writeFileSync(`${target}.tmp`, JSON.stringify(family, null, 2) + "\n");
  renameSync(`${target}.tmp`, target);
}

function sync() {
  try {
    copyInPlace(join(root!, "dist/vscode"), vscode!);
  } catch (error) {
    console.error(`VS Code: could not copy the dev extension: ${error}`);
  }
  if (zed)
    try {
      syncZed(zed);
    } catch (error) {
      console.error(`Zed: could not copy the dev theme: ${error}`);
    }
}

// Read the log position first, so a build that finishes during the first
// copy is not missed.
let offset = statSync(log).size;
sync();
if (once) process.exit(0);

// Follow the watcher log and sync after each "[build] ready" line.
let partial = "";
watchFile(log, { interval: 250 }, (current) => {
  if (current.size < offset) offset = 0; // log was truncated
  if (current.size === offset) return;
  const buffer = Buffer.alloc(current.size - offset);
  const fd = openSync(log, "r");
  try {
    readSync(fd, buffer, 0, buffer.length, offset);
  } finally {
    closeSync(fd);
  }
  offset = current.size;
  const lines = (partial + buffer.toString("utf8")).split("\n");
  partial = lines.pop() ?? "";
  if (lines.some((line) => line === "[build] ready")) sync();
});

// Stop with the parent script, however it ends, and remove the Zed copy.
function stop() {
  unwatchFile(log!);
  if (zed) rmSync(zed, { force: true });
  process.exit(0);
}
process.on("SIGTERM", stop);
process.on("SIGINT", stop);
const parent = process.ppid;
setInterval(() => {
  try {
    process.kill(parent, 0);
  } catch {
    stop();
  }
}, 1000);
