---
agent:
  instruction: Preserve shared theme roles and interaction rules across Ink and Canvas. Keep public overrides independent and account for the other controls affected by shared editor keys.
  on-change:
    - shared/themes/**
    - shared/theme.ts
---

# Theme rules

Ink and Canvas share the same design rules, not the same palette. The [theme contract](../theme.ts) defines roles by what they communicate. Each variant assigns colors to those roles, and editor adapters map them to native controls. Neovim is the color reference, but VS Code and Zed can use different native cues to communicate the same state.

## Surfaces and borders

Use depth to show what a surface does. The outer frame recedes, docks hold supporting content, editors and terminals are work surfaces, and floating menus and pickers sit above them. Choose a role by the surface's purpose, not by which other role happens to have the same color. A sidebar and the current editor line are separate roles.

Use a consistent neutral border for resting controls and popup edges where a border is needed. Internal dividers should be quieter. Keep keyboard focus distinct from both a resting border and selection. A split divider separates work surfaces, whether or not either pane has focus.

## Interaction states

Compare a state with the resting fill of that same control or row, not with the editor background. Start with one visible palette step for hover. Keep the same hue family as the resting fill, including when it is an accent color.

| State             | Compare with                                    | Ink                      | Canvas                  |
| ----------------- | ----------------------------------------------- | ------------------------ | ----------------------- |
| Hover             | Resting fill                                    | Lighter                  | Darker                  |
| Pressed           | Hover fill                                      | Same or one step lighter | Same or one step darker |
| Selected list row | Resting fill and hover fill on the same surface | Lighter than hover       | Darker than hover       |

Selection is persistent; hover and press are temporary. When the editor supports both, use a checkmark or another persistent cue to distinguish a saved choice from the row the pointer or keyboard is about to activate. A compact switcher may use the same fill for hover and selection if a separate cue still identifies the selected scope. A selected item does not need to change fill again on hover.

Keyboard focus uses a distinct neutral outline rather than another step in the hover sequence. Disabled controls use readable, subdued text and do not show actionable hover or press. An unselected but available control is not disabled.

## Text and accents

**Secondary text** and the **secondary accent** are different roles:

- **Primary text** is the default for labels and entered values. Hover should not change the label color unless it needs more contrast.
- **Secondary text** is a subdued, readable foreground for supporting text, such as placeholders. It is not an accent. Entered text returns to the primary text role.
- **Primary accent** is the shared emphasis color for cues such as links and active indicators.
- **Secondary accent** is a separate emphasis color used for filled action buttons. Hover changes that fill's shade, not its hue family. Choose a light or dark label that stays readable on the resting, hovered, and pressed fills.

Keep status and syntax colors independent of both UI accents.

## Control families

| Family                        | Treatment                                                                                                                                                     |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Input controls                | Text fields, dropdown triggers, checkboxes, and switches share a resting treatment and a focus rule. A value, check, or on state remains clear without hover. |
| Popups and list rows          | Treat an opened dropdown as a floating surface, separate from its trigger. Its options follow the same interaction rules as other list rows.                  |
| Action buttons                | Use the secondary accent for filled actions and neutral or unfilled styles for quieter actions. An ordinary button does not stay selected after a click.      |
| Scope switchers and file tabs | Both indicate where the user is, but they are distinct roles. Use a persistent cue suited to each instead of making a settings switcher look like a file tab. |

Editor theme keys can affect several families at once. Before changing a shared key, check its other consumers on their actual surfaces. If an editor cannot express a state independently, use the closest native cue without breaking other controls. Likewise, keep separate public overrides independent even when they share a default. The [shared source overview](../README.md) explains where color roles, text styles, and adapter mappings belong.
