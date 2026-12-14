# AdwSidebar and AdwViewSwitcherSidebar (libadwaita 1.9+)

Ready-made adaptive sidebars. Before 1.9 apps hand-built `GtkListBox.navigation-sidebar`
(see [overlay-split-view.md](overlay-split-view.md)); that still works and is
the fallback for libadwaita < 1.9.

## AdwSidebar

Sections (`AdwSidebarSection`, optional title/suffix/menu-model) contain items
(`AdwSidebarItem`: `title`, `subtitle`, `icon-name`, `tooltip`, `prefix`, `suffix`,
`visible`, `enabled`). Supports `filter` (search) with a `placeholder` empty state,
context menus (`menu-model` + `setup-menu` signal), drag-and-drop targets, and
`mode`: `sidebar` or `page` (boxed-list page, for use when collapsed).

```blueprint
Adw.NavigationSplitView split_view {
  Adw.Breakpoint { /* in the window */ }
  sidebar: Adw.NavigationPage { title: _("Library");
    child: Adw.ToolbarView { [top] Adw.HeaderBar {}
      content: Adw.Sidebar sidebar {
        mode: sidebar;      // breakpoint setter flips to `page` when collapsed
        Adw.SidebarSection {
          Adw.SidebarItem { title: _("Albums"); icon-name: "media-optical-symbolic"; }
          Adw.SidebarItem { title: _("Artists"); icon-name: "avatar-default-symbolic"; }
        }
      }; }; };
}
```

Handle the `activated` signal to call `split_view.show_content = true` while collapsed.
`selected` / `selected-item` expose the selection (`Gtk.INVALID_LIST_POSITION` = none).
With `AdwOverlaySplitView` keep `mode: sidebar` (the pane is still a sidebar when collapsed).
`prefix`/`suffix` slots on the sidebar and view-switcher sidebar are 1.10+.

## AdwViewSwitcherSidebar

Same look, but driven by an `AdwViewStack`: set `stack` and each `AdwViewStackPage`
(title, icon-name, badge-number, needs-attention) becomes an item. Group pages into sidebar
sections with `AdwViewStackPage:starts-section` and `:section-title` (a switcher feature unique
to this widget). Connect `activated` to show the content pane while collapsed.

```blueprint
Adw.ViewSwitcherSidebar { stack: stack; }
```

Real use: GNOME Characters (`AdwSidebar` + `AdwSidebarSection` in `sidebar.ui`), GNOME Settings-style apps. Docs: libadwaita `doc/adaptive-layouts.md`.
