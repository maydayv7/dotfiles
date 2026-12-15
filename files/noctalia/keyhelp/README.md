# Keyhelp

Keyhelp is a shortcut reference for Umbriel.
The Desktop tab displays the compositor's shortcuts.
The focused application selects the initial tab.

- Tab / Shift+Tab: move between controls
- Ctrl+Tab / Ctrl+Shift+Tab: switch application tabs and clear search
- Mouse wheel / touchpad: scroll through all matching shortcuts
- Up / Down: Press or hold to move through results one at a time
- Page Up / Page Down: Press or hold to move through results eight at a time
- Ctrl+Home / Ctrl+End: jump to the first/last result
- Ctrl+F: focus search
- Clear: clear search and focus the input
- Escape, outside click, or Super+/: close

## Integration

The desktop supplies the Umbriel executable path and invokes the controller.

```sh
noctalia msg plugin maydayv7/keyhelp:controller all toggle umbriel
```

The controller queries the focused app before opening the panel - a failed query falls back to Desktop.  
Ordinary `panel-toggle maydayv7/keyhelp:panel` is available for development.

The optional `maydayv7/keyhelp:submap` bar widget shows the active Umbriel submap.
It disappears on exit or disconnect.

## Maintaining shortcuts

Edit [`shortcuts.json`](./shortcuts.json).
Groups contain `name` and ordered `entries`.
Entries contain `keys` and `description`. `gap_before` (optional) adds separation.
Aliases match app IDs exactly.
The Desktop page declares `compositor = "umbriel"`.

`keys` alternates between key combinations (arrays) and connectors (`"or"`, `"/"`, `"and"`, or `"then"`).
Each combination contains the keys pressed together. For example:

```json
{"keys": [["SUPER", "Q"], "or", ["ALT", "F4"]], "description": "Quit application"}
{"keys": [["CTRL", "K"], "then", ["CTRL", "S"]], "description": "Keyboard shortcuts"}
{"keys": [["CTRL", "SHIFT", "/"]], "description": "Command palette"}
```

---

- [Runtime API](https://docs.noctalia.dev/noctalia/plugins/development/runtime-api/)
- [Plugin UI](https://docs.noctalia.dev/noctalia/plugins/development/declarative-ui/)
