# AdwNavigationSplitView (libadwaita 1.4+)

Sidebar + content side by side; when `collapsed` it becomes a two-page
`AdwNavigationView` (sidebar page, content page). The standard master-detail
container. For a sidebar that overlays instead of pushing, see
[overlay-split-view.md](overlay-split-view.md).

```blueprint
Adw.ApplicationWindow {
  default-width: 800; default-height: 600; width-request: 360;
  Adw.Breakpoint { condition ("max-width: 400sp") setters { split_view.collapsed: true; } }
  content: Adw.NavigationSplitView split_view {
    sidebar: Adw.NavigationPage { title: _("Items");
      child: Adw.ToolbarView { [top] Adw.HeaderBar {} content: /* AdwSidebar or ListBox.navigation-sidebar */ }; };
    content: Adw.NavigationPage { title: _("Details"); tag: "details";
      child: Adw.ToolbarView { [top] Adw.HeaderBar {} content: /* details */ }; };
  };
}
```

| Property | Notes |
|----------|-------|
| `collapsed` | Set via breakpoint; do not toggle manually from size code |
| `show-content` | While collapsed, which page is visible; set `true` in the sidebar's `activated`/row-activated handler |
| `sidebar-position` | `start`/`end` (1.7+) |
| `min-sidebar-width`, `max-sidebar-width`, `sidebar-width-fraction`, `sidebar-width-unit` | Defaults 180 / 280 / 0.25 (see [tokens/sizing.md](../tokens/sizing.md)) |

Both pages need their own `AdwHeaderBar`; the content page gets the back button automatically when collapsed.
