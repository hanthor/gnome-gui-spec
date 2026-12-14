# Blueprint (blueprint-compiler) — what changed

> Verified 2026-12-14 against `gitlab.gnome.org/GNOME/blueprint-compiler`
> (`NEWS.md`, `docs/`). Latest tag: **0.22.2**. The version in your distro may be
> much older (the one on the machine that produced this refresh was 0.12.0, which
> predates everything below).

## Syntax reminders for the newer Adw widgets

```blueprint
using Gtk 4.0;
using Adw 1;

// AdwAlertDialog: responses are an extension block, not children
Adw.AlertDialog {
  heading: _("Discard Changes?");
  body: _("Unsaved changes will be lost.");
  default-response: "cancel";
  close-response: "cancel";
  responses [
    cancel: _("_Cancel"),
    discard: _("_Discard") destructive,
  ]
}

// AdwBreakpoint: condition + setters
Adw.Breakpoint {
  condition ("max-width: 500sp")
  setters { split_view.collapsed: true; }
}
```

Response appearance keywords inside `responses [ ]` are `suggested`, `destructive`,
and `disabled` (flags combine: `destructive disabled`); XML equivalent is
`<response appearance="...">`. Source: `docs/reference/extensions.rst`.

## Notable compiler changes since 0.12

| Version | Change |
|---------|--------|
| 0.14 | `decompile` subcommand (XML `.ui` -> `.blp`); `after` signal flag; string arrays; `translatable="yes"` output (gettext-compatible); unused-import warning; `Gtk.ColumnViewRow/Cell`, `Gtk.ListHeader` in `BuilderListItemFactory` |
| 0.18 | Inline menus as property values (matches GtkBuilder) |
| 0.20 | **`lint` subcommand** (accessibility/best-practice rules, e.g. `missing_user_facing_properties`, `avoid_all_caps`); `Gtk.TryExpression`; `null` in expressions; formatter wraps long lines; `--minify`; `help-text` and `visited` accessible properties; language-server completions; reads typelibs via libgirepository |
| 0.22 | Extern enum types; `GList` in expressions; minimum Python 3.9 |

## Use in this repo's workflow

- `scripts/lint-app.sh` compiles every `.blp` if `blueprint-compiler` is installed.
- If your compiler has the linter (0.20+), also run `blueprint-compiler lint <file.blp>`.
- Deprecated-widget reporting in Blueprint files: `GTK_DEBUG=builder` (libadwaita 1.9+) prints deprecations at runtime for all standard widgets, complementing the static grep in `lint-app.sh`.
