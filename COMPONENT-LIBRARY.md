# Component Library — Widget Index

> One widget = one file in [components/](components/). Read only the file you
> need. Design values (spacing, typography, CSS classes, sizing) live in
> [tokens/](tokens/).

## Windows & Chrome

| Widget | File |
|--------|------|
| AdwApplicationWindow | [components/application-window.md](components/application-window.md) |
| AdwHeaderBar | [components/header-bar.md](components/header-bar.md) |
| AdwToolbarView | [components/toolbar-view.md](components/toolbar-view.md) |
| GtkWindowHandle | [components/window-handle.md](components/window-handle.md) |

## Navigation

| Widget | File |
|--------|------|
| AdwViewStack + AdwViewSwitcher | [components/view-stack.md](components/view-stack.md) |
| AdwNavigationView + NavigationPage | [components/navigation-view.md](components/navigation-view.md) |
| AdwOverlaySplitView (sidebar) | [components/overlay-split-view.md](components/overlay-split-view.md) |
| AdwTabView + TabBar + TabOverview + TabButton | [components/tab-view.md](components/tab-view.md) |
| AdwBottomSheet | [components/bottom-sheet.md](components/bottom-sheet.md) |
| AdwNavigationSplitView | [components/navigation-split-view.md](components/navigation-split-view.md) |
| AdwSidebar + AdwViewSwitcherSidebar (1.9+) | [components/sidebar.md](components/sidebar.md) |
| AdwToggleGroup + AdwInlineViewSwitcher (1.7+) | [components/toggle-group.md](components/toggle-group.md) |
| GtkStack (transitions) | [components/stack.md](components/stack.md) |

## Dialogs

| Widget | File |
|--------|------|
| AdwDialog (1.5+) | [components/dialog.md](components/dialog.md) |
| AdwAlertDialog | [components/alert-dialog.md](components/alert-dialog.md) |
| AdwShortcutsDialog (1.8+) | [components/shortcuts-dialog.md](components/shortcuts-dialog.md) |
| AdwPreferencesDialog / AdwAboutDialog | [skills/preferences-dialog](skills/preferences-dialog/SKILL.md), [skills/about-dialog](skills/about-dialog/SKILL.md) |

## Adaptive Layout

| Widget | File |
|--------|------|
| AdwBreakpoint + BreakpointBin | [components/breakpoint.md](components/breakpoint.md) |
| AdwMultiLayoutView + Layout + LayoutSlot | [components/multi-layout-view.md](components/multi-layout-view.md) |
| AdwClamp | [components/clamp.md](components/clamp.md) |
| AdwWrapBox (1.7+) | [components/wrap-box.md](components/wrap-box.md) |

## Preferences & Rows

| Widget | File |
|--------|------|
| AdwPreferencesPage + PreferencesGroup | [components/preferences-group.md](components/preferences-group.md) |
| AdwActionRow (+ Switch, CheckButton radio, selectable subtitle) | [components/action-row.md](components/action-row.md) |
| AdwSwitchRow | [components/switch-row.md](components/switch-row.md) |
| AdwComboRow | [components/combo-row.md](components/combo-row.md) |
| AdwSpinRow | [components/spin-row.md](components/spin-row.md) |
| AdwButtonRow | [components/button-row.md](components/button-row.md) |
| AdwExpanderRow | [components/expander-row.md](components/expander-row.md) |

## Controls & Menus

| Widget | File |
|--------|------|
| GtkButton (all styles) | [components/button.md](components/button.md) |
| AdwSplitButton | [components/split-button.md](components/split-button.md) |
| GtkMenuButton + menu models | [components/menu.md](components/menu.md) |
| GtkPopover | [components/popover.md](components/popover.md) |
| GtkSearchEntry | [components/search-entry.md](components/search-entry.md) |
| GtkShortcutController | [components/shortcut-controller.md](components/shortcut-controller.md) |
| AdwCssClassBinding (1.10+) | [components/css-class-binding.md](components/css-class-binding.md) |

## Feedback & Status

| Widget | File |
|--------|------|
| AdwStatusPage | [components/status-page.md](components/status-page.md) |
| AdwToast + ToastOverlay | [components/toast.md](components/toast.md) |
| AdwSpinner | [components/spinner.md](components/spinner.md) |
| AdwSpinnerPaintable | [components/spinner-paintable.md](components/spinner-paintable.md) |
| AdwAvatar | [components/avatar.md](components/avatar.md) |
| GtkRevealer | [components/revealer.md](components/revealer.md) |

## Text & Lists

| Widget | File |
|--------|------|
| GtkInscription (text overflow) | [components/inscription.md](components/inscription.md) |
| GtkCenterBox | [components/center-box.md](components/center-box.md) |
| GtkFlowBox (wrapping grid) | [components/flow-box.md](components/flow-box.md) |
| GtkListHeader (ListView sections) | [components/list-header.md](components/list-header.md) |
| Filter/Flatten/Map list models | [components/list-models.md](components/list-models.md) |

## Deprecated

AdwFlap, AdwLeaflet, AdwSqueezer, AdwViewSwitcherTitle, AdwMessageDialog, AdwAboutWindow, AdwPreferencesWindow, GtkDialog, …: [components/deprecated.md](components/deprecated.md) (replacements + versions); [components/flap.md](components/flap.md) kept for reading old code.

Availability by libadwaita version: [reference/versions.md](reference/versions.md).

## Recipes

Window skeletons combining the above: [reference/layout-recipes.md](reference/layout-recipes.md)
and [reference/app-templates.md](reference/app-templates.md).
