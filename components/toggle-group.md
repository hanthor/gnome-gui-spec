# AdwToggleGroup / AdwToggle and AdwInlineViewSwitcher (libadwaita 1.7+)

An exclusive group of toggles (icon, label, both, or custom child). Replaces
hand-made `.linked` boxes of `GtkToggleButton` with a shared `group`.
`AdwInlineViewSwitcher` is the same control bound to an `AdwViewStack`.

```blueprint
Adw.ToggleGroup {
  active-name: "grid";
  Adw.Toggle { name: "grid"; icon-name: "view-grid-symbolic"; tooltip: _("Grid View"); }
  Adw.Toggle { name: "list"; icon-name: "view-list-symbolic"; tooltip: _("List View"); }
}

Adw.InlineViewSwitcher { stack: stack; display-mode: labels; }  // labels | icons | both
```

| Property | Notes |
|----------|-------|
| `active` / `active-name` | Index / `Toggle:name` of the selected toggle; bind to a GSettings key or action |
| `homogeneous`, `can-shrink` | Equal widths; allow label ellipsizing |
| `orientation` | Vertical is mostly useful for icon-only groups |
| `AdwToggle:description` | 1.9+ |

Style: `.flat` (no background), `.round` (rounded). Icon-only toggles need `tooltip`.
Use for 2-4 *view or mode options inside a page*; use `AdwViewSwitcher` for top-level
pages, `AdwSidebar` for many.
