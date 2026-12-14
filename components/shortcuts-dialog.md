# AdwShortcutsDialog (libadwaita 1.8+; replaces GtkShortcutsWindow)

Searchable keyboard-shortcut overview. Not available in 1.5-1.7 (the older
spec text said 1.6: that was wrong; the type is `ADW_AVAILABLE_IN_1_8`).

```blueprint
using Adw 1;
Adw.ShortcutsDialog shortcuts_dialog {
  Adw.ShortcutsSection {
    title: _("General");
    Adw.ShortcutsItem { title: _("Search"); accelerator: "<Control>f"; }
    Adw.ShortcutsItem { title: _("Quit"); action-name: "app.quit"; }
  }
}
```

`AdwShortcutsItem` has `title`, `subtitle`, `accelerator`, `action-name` (fully qualified;
takes the accelerator from the action), and `direction` (`ltr`/`rtl`). Accelerator format
(`AdwShortcutLabel`): `<Control>C` (single, `Gtk.accelerator_parse` format), `<Shift>A Home`
(space = alternatives), `<Alt>1...9` (range), `Control_L&Control_R` (simultaneous). A section
without a title subdivides the previous one.

**Autowiring:** if the resource `shortcuts-dialog.ui` (in the application's resource base
path) defines an `AdwShortcutsDialog` with ID `shortcuts_dialog`, `AdwApplication` creates
the `app.shortcuts` action and the Ctrl+? accelerator for you. Otherwise present manually with
`dialog.present(window)`. `AdwShortcutLabel` renders one accelerator in your own UI.
Full recipe: [skills/shortcuts-window](../skills/shortcuts-window/SKILL.md).
