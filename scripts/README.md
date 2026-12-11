---
agent:
  instruction: Keep these build and source boundaries current when this directory changes.
  on-change: "scripts/**"
---

# Build and validation commands

Install mise, then run `mise install` and `mise exec -- npm ci --ignore-scripts` at the repository root. mise provides Node 22 and npm. `mise run build` builds every target; `mise run watch` rebuilds after edits. Both accept a target and output root, for example `mise run build neovim /tmp/theme-build`. Each build checks TypeScript, renders into a sibling staging directory, then publishes under a per-target lock. A failed render leaves previous output intact. Confirm a lock owner has stopped before manually removing a stale lock.

`build/build.ts` is the common dispatcher. `build/assemble.py` is a compatibility wrapper for Python release tooling. `test/bootstrap.lua` loads only `dist/neovim` for tests; `mise run test` builds it first and isolates Neovim state under `.tests`. `mise run check` runs the build, type, format, Node, Lua, and Python checks. Release checks also need the pinned Python dependencies in `scripts/ci/release/requirements.txt` and Node dependencies installed with `mise exec -- npm ci --prefix scripts/ci/release --ignore-scripts`.

`generate.ts` updates extras and the palette Markdown. The generation action uses it plus panvimdoc to produce Neovim help from the root README. Never hand-edit generated help. PR validation generates these files and uploads them for inspection. The post-merge publisher commits only generated files; normal source work still requires PR review. `ci/release/` owns independent versions and frozen artifact publication.

`mise run dev [ink|canvas]` runs `dev/editors.sh`. It starts one watcher for all targets, waits for the first build, then opens VS Code and Zed on the repository and Neovim in the foreground. Closing Neovim stops the watcher. All three editors pick up each rebuild without a reload. Neovim reloads through `.lazy.lua`. `dev/sync.ts` copies each build to where VS Code and Zed watch for theme changes: VS Code uses an isolated profile under the ignored `.dev/` directory and loads `.dev/vscode-extension` as its development extension, whose files are overwritten in place (the build replaces `dist/vscode` as a whole directory, which would break VS Code's watch on the theme file); Zed reloads an extension only when its manifest changes, so the Zed theme is copied to Zed's user themes directory as `kanagawa-paper-dev.json` with " (dev)" names, which Zed watches. Select the "(dev)" theme in Zed once; the script leaves Zed's theme setting alone. `sync.ts` exits with the script and removes the Zed copy, so Zed no longer has the "(dev)" theme until the next run. The script needs Bash. It is tested on Linux; the macOS fallbacks (`nohup` when `setsid` is missing) are not yet tested.

`ci/` contains hosted publication entry points and their dependencies. `build/` contains shared build and assembly tools; `test/` contains test runners and bootstrap code. Generation remains at this level. `theme-audit/` contains the Neovim syntax specimen, contributor fixtures, editor collectors, and evidence comparison tools; it is not included in theme distributions.

Build output, local previews, and temporary experiments are disposable.

## Generated-file inventory

Paths below use the default output root, `dist`. Build output is disposable; checked-in generated files are maintained by the generation workflow.

| Source                                                                                                      | Generator                                          | Output                                                                                                   |
| ----------------------------------------------------------------------------------------------------------- | -------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `shared/palette.ts`, `shared/themes/*.ts`, `packages/neovim/adapter.ts`                                     | `packages/neovim/build.ts`                         | `dist/neovim/lua/kanagawa-paper/palette.lua`, `themes/{ink,canvas}.lua`, `generated_types.lua`           |
| Shared theme definitions and `packages/vscode/adapter.ts`                                                   | `packages/vscode/build.ts`                         | `dist/vscode/themes/kanagawa-paper-{ink,canvas}-color-theme.json`                                        |
| Shared theme definitions and `packages/zed/adapter.ts`                                                      | `packages/zed/build.ts`                            | `dist/zed/themes/kanagawa-paper.json`                                                                    |
| Shared theme definitions and `packages/extras/adapters/*.ts`; output names in `packages/extras/registry.ts` | `packages/extras/build.ts`                         | `dist/extras/**`; `scripts/generate.ts` publishes the same files to checked-in `extras/**`               |
| `shared/palette.ts` and shared theme definitions                                                            | `scripts/build/build.ts` success marker            | `dist/.neovim-build.json` preview swatches consumed by `.lazy.lua`                                       |
| `shared/palette.ts`                                                                                         | `scripts/generate.ts`                              | Checked-in `palette_colors.md`                                                                           |
| Root `README.md`                                                                                            | panvimdoc in `.github/actions/generate/action.yml` | Checked-in `packages/neovim/doc/kanagawa-paper.nvim.txt`, copied into `dist/neovim/doc/` during assembly |

Target builders also copy runtime files, package metadata, licenses, and assets into their distribution. Those copies remain owned by their source files. `scripts/build/targets.ts` registers application targets; `packages/extras/registry.ts` registers extras. Edit the source or generator, then rebuild the affected output.
