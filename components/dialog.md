# AdwDialog (adaptive dialog, libadwaita 1.5+)

Replaces `GtkDialog` and separate dialog `GtkWindow`s. Presents as a floating
sheet over the parent window on desktop and as a bottom sheet when the window is
narrow (`presentation-mode: auto`). It is a *widget*, not a window: it has no
window controls of its own (a close button only, added by the header bar), is not
resizable, can never exceed its parent window, and is transient (cannot collapse into
a bottom bar: use `AdwBottomSheet` for that).

```blueprint
template $MyDialog: Adw.Dialog {
  title: _("Rename Item");
  content-width: 400;
  // content-height / follows-content-size: true to hug the content
  child: Adw.ToolbarView {
    [top] Adw.HeaderBar {}
    content: Adw.Clamp { /* form */ };
  };
}
```

```python
dialog = MyDialog()
dialog.present(self)        # parent: the window (or a widget inside it) to show over
```

| Property | Meaning |
|----------|---------|
| `child` | Content; wrap in `AdwToolbarView` + `AdwHeaderBar` (it shows the dialog title and a close button automatically) |
| `title` | Shown in the header bar and in the window switcher |
| `content-width` / `content-height` | Preferred floating size; `follows-content-size: true` tracks content size instead |
| `presentation-mode` | `auto` (default), `floating`, `bottom-sheet` |
| `can-close` | `false` blocks close and emits `close-attempt` (use for unsaved changes, then `force_close()`) |
| `default-widget` / `focus-widget` | Enter target / initial focus |

With `AdwBreakpoint` inside a dialog, set `width-request`/`height-request` yourself (no automatic minimum).

Methods: `present(parent)`, `close()` (respects `can-close`), `force_close()`. Signals: `close-attempt`, `closed`.

Rules: use `AdwAlertDialog` for questions, `AdwPreferencesDialog` for settings,
`AdwAboutDialog` for About, `AdwShortcutsDialog` for shortcuts. Use `AdwDialog`
only for custom content. Migration guide: libadwaita `doc/migrating-to-adaptive-dialogs.md`.

A modal `AdwWindow`/`GtkWindow` with `modal: true` or a `transient-for` parent is a dialog in all but name: make it an `AdwDialog` (1.5+). A parentless top-level window (a splash or gate window shown before any main window exists) cannot be one and is fine. `lint-app.sh` reports the former from libadwaita 1.5 (a warning below that).
