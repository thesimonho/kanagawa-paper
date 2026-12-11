---
agent:
  instruction: Preserve these baselines and their documented behavior differences; do not refresh them to make a regression pass.
  on-change: tests/fixtures/**
---

# Regression fixtures

These fixtures capture reference Lua behavior and generated application output:

- `colors.json`: all 140 palette names/hexes and 141 default roles in each variant.
- `math.json`: 840 outputs from the original Lua color helper.
- `artifacts.json`: SHA-256 of 39 extras and two VS Code theme JSON files.
- `runtime.json`: hashes of sorted JSON snapshots from `tests/neovim/runtime_snapshot.lua`, covering both variants with defaults, palette/role/callback overrides, and color balance.

The runtime fixture records the theme's calculated groups, not editor-version-specific builtin highlights. Fixtures are verification evidence, not source inputs. Change an expectation only when the intended behavior changes, and document the difference.

UI emphasis shares the primary accent. Ink's `ui.special` changes from `#8ea49e` to `#658594`; Canvas stays unchanged. The color fixture, three Ink runtime hashes, and Ink artifact hashes for VS Code, fzf, Lazygit and WezTerm include this change. Palette values, syntax special roles and independent public overrides remain intact.

Nushell `shape_garbage` resolves its foreground from `ui.text.secondary` (legacy `ui.fg_dim`), and Zellij resolves its three header metadata fields. The four affected Ink/Canvas artifact hashes include these resolved values.

VS Code line-number colors use the dedicated shared roles: Ink `#54546D`/`#c4b28a` and Canvas `#92928b`/`#6c828c` for normal/active numbers. The two VS Code artifact hashes include these values. Neovim's original role and runtime comparisons omit the additive `ui.line_numbers` fields, which have separate default, palette, and override checks; existing highlight snapshots remain unchanged.

VS Code diagnostic info/hint colors, matched-bracket foreground, inlay background, and status-bar foreground use the corresponding Neovim roles. The VS Code artifact hashes include those mappings. Zed's special punctuation and built-in variables use the symbol and constant colors, respectively.

VS Code editor and terminal selections use the opaque shared selection color. Hover backgrounds use the floating-window surface. Both VS Code artifact hashes include these values; occurrence and other-search highlights retain their separate transparency.

Neovim runtime snapshots use the dedicated indent-scope color for `IblScope`, `IndentBlanklineContextChar`, and `IndentBlanklineContextStart`, matching Snacks. Ordinary guide colors and the legacy context underline style remain unchanged.

Mini.hipatterns NOTE/TODO backgrounds match the corresponding Tree-sitter comment captures. nvim-cmp completion borders and thumbs use the same menu roles as Blink. Tree-sitter context line numbers consume the dedicated default line-number role while retaining the context background. Runtime hashes include the comment and completion color changes; default context line-number colors remain unchanged.

Active indent defaults match the ordinary guide colors used by Mini: Ink `#363646`, Canvas `#d1cfc5`. The color fixture, runtime hashes, and VS Code artifact hashes include these defaults. Mini.indentscope consumes the active scope role, matching Snacks and indent-blankline while preserving independent ordinary-guide overrides.

Blink and nvim-cmp scrollbar tracks use the dedicated menu track background. Blink signature-help borders link to `FloatBorder`, matching its documentation popup. Runtime hashes include these highlight changes.

Neo-tree directory names and icons link to `Directory`, matching Nvim-tree and Mini. Mini picker match ranges link to `Search`, matching Snacks. Runtime hashes include these link changes.

Scrollview TODO markers link to `DiagnosticSignInfo`; XXX markers link to `DiagnosticSignHint`, matching Tree-sitter comment semantics. Runtime hashes include these link changes.

Floaterm border backgrounds follow `FloatBorder`; Mini's active signature parameter follows `LspSignatureActiveParameter`. Runtime hashes include those changes. VS Code hover borders use the floating-border foreground, and active list selections use the alternate current-line background shared by Neovim pickers; VS Code artifact hashes include both changes.

Built-in function, tag, and selector roles are additive shared semantics; the color fixture includes their Neovim projections. Runtime hashes include shared bold function/type defaults, italic Tree-sitter comments, parser-style built-in functions, the selected completion/tree/debugger/icon treatments, rainbow headings on the p1 surface, and the editor-background foreground for legacy TODO markers. The three Mini icon changes use the selected error, warning, and terminal-magenta colors; other icon families remain unchanged. VS Code artifact hashes include the floating Quick Open surface/text, picker focus surface, conflict error color, parser-style built-ins and markup tags, and bold string escapes. Zed uses those shared syntax colors/styles, type-colored CSS selectors, and error severity for conflicts.

Telescope field results link to `@variable.member`, and Grug-far command headers link to `@markup.link.url`. Runtime hashes include these current capture links.

VS Code maps generic import/declaration scopes, modules, built-in types and variables, booleans, and builtin-qualified semantic tokens to Neovim’s corresponding roles and emphasis. The two VS Code artifact hashes include these selector changes. Broad builtin constants retain fallback styling because some providers use the same classification for booleans and null values. Built-in variable italics use specific scopes: grammars can classify both a receiver value and a type such as Rust `Self` under `variable.language.self`. Neovim colors and runtime hashes remain unchanged.

VS Code semantic variables marked `classMember` use the member foreground, including declarations; readonly class members retain the constant foreground. Parameter declarations and definitions inherit the base parameter role so custom subtypes retain their own foregrounds. Both VS Code artifact hashes include these general selectors.

VS Code import `from` and `export` scopes and storage types inside variable-declaration expressions use keyword roles. Semantic properties use Neovim’s LSP property/Identifier color; property accesses without semantic tokens use the Tree-sitter member color. Readonly properties retain the constant role. Both VS Code artifact hashes include these mappings.

VS Code semantic static variables use the shared constant foreground, matching Neovim. Both VS Code artifact hashes include this mapping.

Zed structural and focused borders use the shared m3 surface tone. The Zed theme artifact hash includes this mapping.

Canvas active line numbers use canvasBlue1 across targets; Ink retains dragonYellow. Canvas runtime and VS Code hashes include this change.

Zed keyword.import captures use the shared preprocessor foreground instead of falling back to the ordinary keyword style.

Zed gutter backgrounds match the editor surface, corresponding to Neovim default gutter=false and VS Code. The dedicated shared gutter role remains available to Neovim gutter=true.

Named text-style policy supplies syntax, markup, and UI emphasis. Comments and documentation/docstrings are italic; deprecated text uses strikethrough where supported. Structural function names, calls, declaration names, and control flow are bold; supporting data and general type references remain plain. Neovim runtime and VS Code artifact hashes include these intentional style changes; colors are unchanged. VS Code retains whole-style replacement semantics for base tokens, with style-only deprecated overlays that outrank those resets. Its built-in member reset uses equivalent explicit false attributes.

Zed emits normal weight/style for disabled attributes and accepts disabled unsupported decorations without extra fields. Documentation styles are italic; strikethrough remains unsupported by the pinned theme format. Bundled Lualine inactive sections consume the shared inactiveStatusline role. Diagnostic and spelling decorations remain separate.

Structural bold adds parser call/definition captures and style-only semantic declaration/definition modifiers. Generic function tokens use a bold fallback; semantic keywords in Neovim leave parser control-flow emphasis intact. Existing color values are unchanged. The six runtime and two VS Code artifact hashes include this style-only change.

Base types inherit contextual emphasis so callable types can keep call styling. VS Code limits lexical built-in function emphasis to call context, preserving callable-variable emphasis. Its decorators use plain attribute styling, including semantic decorator modifiers. Runtime and VS Code hashes include these style-only changes; colors are unchanged.

Supplementary italics add independent type-annotation and declaration-metadata roles. VS Code uses contextual type scopes and semantic typeHint/decorator overlays, Neovim parser types/attributes and typeHint groups consume them, and Zed uses distinct annotation captures where available. Base class/type styles remain inheritable and object properties stay unchanged. Runtime and VS Code hashes include style-only changes; colors are unchanged.

Shared importance styling adds bold Markdown strong text/headings and Neovim focus/action roles, plus italic Markdown emphasis/quotes and Neovim supplementary hints/details. Runtime and VS Code artifact hashes include these style changes; existing colors remain unchanged.

Neovim runtime hashes include additive TypeScript/TSX generic type groups and the style-only annotation capture used by the parser query extension. Existing foregrounds and other languages remain unchanged.

Tree roots and opened-file labels use the shared bold navigation styles; runtime snapshots include these emphasis changes without color changes.

Python generic type groups are now color-only and annotation regions use the existing style-only capture. Runtime hashes include the additive type and decorator language groups; all existing colors and shared defaults remain unchanged.

Side panels use the dedicated `ui.surface.sidebar.background` role, matching the inactive-window colors (Ink sumiInk1 `#181820`, Canvas canvasWhite3 `#d8d8d2`), exposed in Neovim as the additive `ui.bg_sidebar`. Neo-tree and Nvim-tree link to `NormalFloat` when focused; unfocused they link to `NormalNC` with `dim_inactive`, otherwise use the sidebar surface (`NONE` when transparent). Neo-tree's float border still links to `FloatBorder`. The color and runtime comparisons omit `ui.bg_sidebar`, which has a separate default check; the six runtime hashes include only these tree highlight changes. VS Code `sideBar.background` and `sideBarSectionHeader.background` and Zed `panel.background` use the sidebar role; for the sidebar alone only Ink changes, because Canvas already resolved to canvasWhite3. VS Code `editorGroupHeader.tabsBackground` uses `ui.tabs.background`, matching Neovim `TabLineFill` and Zed `tab_bar.background`; both VS Code artifact hashes include it.

Editor chrome uses shared sidebar, frame, tab, separator, and focus roles. Ink uses gold and violet accents, and the Lotus violet palette has a progressively darker sequence. Default-role and runtime fixtures cover the intentional changes to sidebars, tabs, dividers, status lines, and accent consumers. Artifact hashes include the extras and VS Code output that use these roles. VS Code list selection uses the shared list role, not the Neovim picker highlight. Zed's adapter checks cover pane, dock, focus, and list roles.

Neovim and Zed map ordinary members to the primary accent. Neovim semantic property declarations and definitions use normal text, and readonly alone does not recolor a binding. Zed uses one property style when its token routing does not distinguish declarations. Ink uses the shared aqua color for built-in functions. The color and runtime fixtures include the Neovim projections.

VS Code ordinary property and class member reads use secondary text. Semantic declarations and definitions retain the main foreground, including readonly fields. TextMate property scopes use secondary text when the grammar does not distinguish a declaration. Local readonly bindings use normal text. Enum members, static variables, built-in members, and language constants retain their dedicated roles.
