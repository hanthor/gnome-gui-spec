# GNOME System Monitor — GUI Widget & Pattern Audit

> **Re-pointed 2026-12-14** against upstream `main` @ `d464bed` (2026-12-10). Every one of the 236 `file:line` citations now resolves (`scripts/verify-citations.py`: 236 ok, 0 drift). 184 citation groups were re-pointed to the current line of the class they name; list entries beyond the first are matched to the class's actual occurrences, so a list can now be shorter than the original where the file no longer holds that many (e.g. `AdwShortcutsSection` is 6 in `shortcuts-dialog.ui`, was cited 7). Prose counts elsewhere in this audit may still describe the original revision.

**Source:** `sources/gnome-system-monitor/data/` (11 `.ui` files, 0 `.blp` files)
**Libraries:** GTK 4.0 + libadwaita 1.0

---

## 1. Widget Inventory (every Adw/Gtk class found)

### Adw (libadwaita) Widgets

| Widget | Files & Lines |
|---|---|
| `AdwActionRow` | `preferences.ui:26`; `procproperties.ui:20,36,57,73,89,110,126,142,158,174,190,206` |
| `AdwAlertDialog` | `renice.ui:3` |
| `AdwApplicationWindow` | `interface.ui:5` |
| `AdwBin` | `disks.ui:3` (template parent) |
| `AdwHeaderBar` | `interface.ui:13`; `lsof.ui:18`; `memmaps.ui:12`; `openfiles.ui:12`; `procproperties.ui:12`; `setaffinity.ui:10` |
| `AdwPreferencesDialog` | `preferences.ui:5` |
| `AdwPreferencesGroup` | `preferences.ui:15,49,60,77,100,137`; `procproperties.ui:17,54,107,224`; `setaffinity.ui:38` |
| `AdwPreferencesPage` | `preferences.ui:11,96,145`; `procproperties.ui:15`; `setaffinity.ui:36` |
| `AdwShortcutsDialog` | `shortcuts-dialog.ui:3` |
| `AdwShortcutsItem` | `shortcuts-dialog.ui:8,18,25,36,43,50,57,68,74,80,86,97,103,109,120,126,132,139,146` |
| `AdwShortcutsSection` | `shortcuts-dialog.ui:5,16,34,66,94,117` |
| `AdwSpinRow` | `preferences.ui:18,103` |
| `AdwSwitchRow` | `preferences.ui:41,52,63,69,80,86,111,117,123`; `setaffinity.ui:44,65` |
| `AdwToolbarView` | `interface.ui:9`; `lsof.ui:16`; `memmaps.ui:10`; `openfiles.ui:10`; `procproperties.ui:10`; `setaffinity.ui:8` |
| `AdwViewStack` | `interface.ui:51` |
| `AdwViewStackPage` | `interface.ui:55,335,396` |
| `AdwViewSwitcher` | `interface.ui:15` |
| `AdwWindow` | `lsof.ui:3`; `memmaps.ui:3`; `openfiles.ui:3`; `procproperties.ui:3`; `setaffinity.ui:3` |
| `AdwWindowTitle` | `memmaps.ui:14`; `openfiles.ui:14`; `setaffinity.ui:14` |

### Gtk (GTK4) Widgets

| Widget | Files & Lines |
|---|---|
| `GtkActionBar` | `interface.ui:356`; `procproperties.ui:270` |
| `GtkAdjustment` | `renice.ui:29` |
| `GtkBox` | `interface.ui:65,79,98,118,157,177,235,255,313,341`; `disks.ui:5`; `lsof.ui:41,59`; `memmaps.ui:21`; `openfiles.ui:21`; `procproperties.ui:276`; `renice.ui:13`; `setaffinity.ui:33` |
| `GtkButton` | `interface.ui:358,381`; `lsof.ui:26`; `procproperties.ui:284,291`; `setaffinity.ui:19,25` |
| `GtkCheckButton` | `lsof.ui:50` |
| `GtkColumnView` | `disks.ui:12`; `lsof.ui:65`; `memmaps.ui:28`; `openfiles.ui:28` |
| `GtkColumnViewColumn` | `disks.ui:29,83,118,153,190,227,264`; `lsof.ui:100,148,182`; `memmaps.ui:44,82,123,164,201,240,281,318,355,392,429`; `openfiles.ui:44,78,112` |
| `GtkExpander` | `interface.ui:75,114,173,251` |
| `GtkFilterListModel` | `lsof.ui:69` |
| `GtkGrid` | `interface.ui:86,125,184,262` |
| `GtkImage` | `disks.ui:52` (in CDATA template); `lsof.ui:121` (in CDATA template) |
| `GtkLabel` | `interface.ui:101,131,142,160,191,201,211,221,238,269,279,289,299,316`; `disks.ui:65,101,136,171,208,245,294,309` (in CDATA templates); `lsof:78,83,110,118,147,155` (in CDATA templates); `memmaps` (12 CDATA labels); `openfiles` (3 CDATA labels); `procproperties.ui:23,39,60,76,92,113,129,145,161,177`; `renice.ui:16,34` |
| `GtkLevelBar` | `disks.ui:326` (in CDATA template) |
| `GtkListBox` | `setaffinity.ui:41,62` |
| `GtkMenuButton` | `interface.ui:28`; `procproperties.ui:300` |
| `GtkRevealer` | `interface.ui:353` |
| `GtkScale` | `preferences.ui:30`; `renice.ui:24` |
| `GtkScrolledWindow` | `interface.ui:61,344`; `disks.ui:8`; `lsof.ui:62`; `memmaps.ui:24`; `openfiles.ui:24` |
| `GtkSearchBar` | `interface.ui:37`; `lsof.ui:35` |
| `GtkSearchEntry` | `interface.ui:43`; `lsof.ui:44` |
| `GtkShortcutController` | `interface.ui:365`; `lsof.ui:224`; `memmaps.ui:513`; `openfiles.ui:155`; `procproperties.ui:315`; `setaffinity.ui:80` |
| `GtkShortcut` | `interface.ui:365`; `lsof.ui:224,227`; `memmaps.ui:513`; `openfiles.ui:155`; `procproperties.ui:315`; `setaffinity.ui:83` |
| `GtkToggleButton` | `interface.ui:21`; `lsof.ui:20` |

### GTK Model/Sorter/Factory Classes

| Class | Files & Lines |
|---|---|
| `GListStore` | `disks.ui:19`; `lsof.ui:75`; `memmaps.ui:25`; `openfiles.ui:26` |
| `GtkBuilderListItemFactory` | `disks.ui:42,95,130,165,202,239`; `lsof.ui:111,159,193`; `memmaps.ui:56,94,135,176,213,252,293,330,367,404`; `openfiles.ui:55,89,124` |
| `GtkFilterListModel` | `lsof.ui:69` |
| `GtkListItem` | (inline CDATA templates in disks, lsof, memmaps, openfiles) |
| `GtkNoSelection` | `lsof.ui:67`; `memmaps.ui:30`; `openfiles.ui:30` |
| `GtkNumericSorter` | `disks.ui:158,195,232`; `lsof.ui:152`; `memmaps.ui:87,128,169,245,286,323`; `openfiles.ui:48` |
| `GtkSingleSelection` | `disks.ui:15` |
| `GtkSortListModel` | `disks.ui:17`; `lsof.ui:85`; `memmaps.ui:32`; `openfiles.ui:32` |
| `GtkStringFilter` | `lsof.ui:72` |
| `GtkStringSorter` | `disks.ui:35,88,123`; `lsof.ui:104,186`; `memmaps.ui:49,206,434`; `openfiles.ui:82,117` |

### Other

| Class | Files & Lines |
|---|---|
| `GSignalGroup` | `disks.ui:248,252` |
| `GsmColumnViewPersister` | `disks.ui:245` |
| `GsmDisksView` | `interface.ui:212`; `disks.ui:2` (template) |
| `GsmLsof` | `lsof.ui:2` (template) |
| `GsmMemMapsView` | `memmaps.ui:2` (template) |
| `GsmOpenFiles` | `openfiles.ui:2` (template) |

### GMenu Model Elements (menus.ui)

`<menu>` (3 menus: generic-window-menu, process-window-menu, process-popup-menu), `<section>`, `<item>`, `<submenu>`, `<attribute>`

---

## 2. Patterns Demonstrated

### Window & Layout Patterns

| # | Pattern | Files |
|---|---|---|
| P1 | **Main app window** — `AdwApplicationWindow` → `AdwToolbarView` → `AdwHeaderBar` + content | `interface.ui:5–9` |
| P2 | **View-switching tabs** — `AdwViewSwitcher` bound to `AdwViewStack` with `AdwViewStackPage` children | `interface.ui:15–49` |
| P3 | **Modal sub-window** — `AdwWindow` with `destroy-with-parent`, `modal`, `AdwToolbarView` + `AdwHeaderBar` | `lsof.ui:3–17` |
| P4 | **Sub-window with AdwWindowTitle** — `AdwHeaderBar` using `title-widget` → `AdwWindowTitle` | `memmaps.ui:12`, `openfiles.ui:12`, `setaffinity.ui:14` |
| P5 | **Preferences dialog** — `AdwPreferencesDialog` → `AdwPreferencesPage` → `AdwPreferencesGroup` | `preferences.ui:5–118` |

### Adw Row Widgets

| # | Pattern | Files |
|---|---|---|
| P6 | **Numeric preference** — `AdwSpinRow` with `climb-rate` and `digits` | `preferences.ui:18,103` |
| P7 | **Boolean toggle preference** — `AdwSwitchRow` with `use-underline` mnemonic | `preferences.ui:41,52,63,69,80,86,111,117,123` |
| P8 | **Read-only property row** — `AdwActionRow` + `GtkLabel` child with `selectable` and CSS class `numeric` | `procproperties.ui:23–29` |
| P9 | **Action row with subtitle-selectable** — `AdwActionRow` using `subtitle-selectable` + CSS class `property` | `procproperties.ui:142,158,174,190` |
| P10 | **Switch row in list box** — `GtkListBox` containing `AdwSwitchRow` children | `setaffinity.ui:44–45` |

### Data Display Patterns

| # | Pattern | Files |
|---|---|---|
| P11 | **ColumnView with sortable columns** — `GtkColumnView` + `GtkColumnViewColumn` with `GtkStringSorter`/`GtkNumericSorter` expressions, bound sorter via `<binding name="sorter">` | `disks.ui:12–34`, `memmaps.ui:28–46` |
| P12 | **ColumnView with GListStore + GtkSortListModel** — `GListStore` → `GtkSortListModel` (sorter bound to column_view) → selection model → column_view.model | `disks.ui:17–29` |
| P13 | **ColumnView with GtkBuilderListItemFactory inline templates** — `GtkBuilderListItemFactory` containing CDATA-wrapped `GtkListItem` template with `<binding>` using `<lookup>` expressions | `disks.ui:42–50` |
| P14 | **ColumnView with GtkFilterListModel** — `GtkFilterListModel` wrapping `GtkSortListModel`, with `GtkStringFilter` bound to a `GtkSearchEntry` | `lsof.ui:44–63` |
| P15 | **ColumnView with closure-based formatting** — `<binding name="label"><closure type="gchararray" function="format_size">...` | `disks.ui:147–150`, `memmaps.ui:66–69` |
| P16 | **ColumnView with GtkLevelBar** — Progress visualization inline in a column | `disks.ui:326` |

### Selection Models

| # | Pattern | Files |
|---|---|---|
| P17 | **Single selection** — `GtkSingleSelection` wrapping a list model | `disks.ui:15–16` |
| P18 | **No selection (read-only list)** — `GtkNoSelection` wrapping a list model | `lsof.ui:67`, `memmaps.ui:30`, `openfiles.ui:30` |

### Search & Filter

| # | Pattern | Files |
|---|---|---|
| P19 | **Search bar with toggle binding** — `GtkSearchBar` with `search-mode-enabled` bidirectionally bound to `GtkToggleButton.active` | `interface.ui:37–43`, `lsof.ui:35–40` |
| P20 | **Search entry** — `GtkSearchEntry` inside `GtkSearchBar`, with `placeholder-text` | `interface.ui:43–45`, `lsof.ui:35–36` |

### UI Details

| # | Pattern | Files |
|---|---|---|
| P21 | **Collapsible expander sections** — `GtkExpander` with `GtkLabel` (bold via Pango `<attributes>`) as label widget and `GtkBox` as child | `interface.ui:79–103` |
| P22 | **Animated revealer + action bar** — `GtkRevealer` with `transition-type="slide-up"` wrapping a `GtkActionBar` | `interface.ui:353–356` |
| P23 | **Action bar with destructive button** — `GtkButton` with CSS class `destructive-action` inside `GtkActionBar` | `interface.ui:356–374` |
| P24 | **GtkScale with draw-value** — `GtkScale` with `draw-value=True` and `value-pos=right` | `preferences.ui:30–32` |
| P25 | **GtkScale with GtkAdjustment** — Scale backed by explicit `GtkAdjustment` object | `renice.ui:29–34` |
| P26 | **GtkLevelBar** — Level bar with `min-value`/`max-value` and bound `value` property | `disks.ui:326–331` |
| P27 | **Menu button with GMenu model** — `GtkMenuButton` with `menu-model` property pointing to a `<menu>` id | `procproperties.ui:300–301` |
| P28 | **GMenu popup hierarchy** — `<menu>` containing `<section>`, `<item>`, `<submenu>` with `action`/`target` attributes | `menus.ui:1–120` |
| P29 | **AdwAlertDialog** — Dialog with `responses`, `extra-child`, `default-response`, `close-response`, and `appearance="destructive"` | `renice.ui:3–42` |
| P30 | **Shortcuts dialog** — `AdwShortcutsDialog` → `AdwShortcutsSection` → `AdwShortcutsItem` with `accelerator` and `action-name` | `shortcuts-dialog.ui:3–99` |

### Binding & Expression Patterns

| # | Pattern | Files |
|---|---|---|
| P31 | **Bidirectional property binding** — `bind-source` + `bind-property` + `bind-flags="bidirectional"` | `interface.ui:36–39`, `lsof.ui:31–34` |
| P32 | **Chained lookup expressions** — `<lookup name="item">GtkListItem</lookup>` → `<lookup name="property" type="ModelType">` | `disks.ui:46`, `lsof.ui:115`, and many ColumnView factories |
| P33 | **Closure binding with GICallable** — `<closure type="gchararray" function="format_size">` calling C functions | `disks.ui:147`, `memmaps.ui:66` |
| P34 | **Signal connection via `<signal>`** — `handler` + `swapped` attributes on objects | `disks.ui:242` |
| P35 | **sync-create binding** — `bind-flags="sync-create"` for widget lifecycle binding | `disks.ui:250` |

### Shortcut & Controller Patterns

| # | Pattern | Files |
|---|---|---|
| P36 | **GtkShortcutController (managed scope)** — Attached as a child of the managed widget | `lsof.ui:224–238`, `memmaps.ui:513–520`, `openfiles.ui:155–161`, `procproperties.ui:315–323` |
| P37 | **Escape-to-close shortcut** — `<GtkShortcut trigger="Escape" action="action(window.close)"/>` | `lsof.ui:224`, `memmaps.ui:513`, `openfiles.ui:155`, `setaffinity.ui:83` |
| P38 | **Delete key shortcut on button** — `GtkShortcutController` child of `GtkButton` with `trigger="Delete"` | `interface.ui:358–364` |

### CSS & Styling Patterns

| # | Pattern | Files |
|---|---|---|
| P39 | **CSS class on widget** — `<style><class name="..."/></style>` | `interface.ui:150 (destructive-action)`, `lsof.ui:189 (view)`, `disks.ui:49 (icon-dropshadow)`, `procproperties.ui:28,44,63,78,99,113,130,145,159,174 (numeric)`, `memmaps.ui:50,71,94,117,139,163,186,208,232,255 (numeric/monospace)`, `procproperties.ui:151,158,165,172 (property)` |
| P40 | **Style class on GtkListBox** — `boxed-list`, `background` | `setaffinity.ui:41,62` |

### Custom Widget Templates

| # | Pattern | Files |
|---|---|---|
| P41 | **Template inheriting from AdwBin** — `<template class="CustomWidget" parent="AdwBin">` | `disks.ui:3` |
| P42 | **Template inheriting from AdwWindow** — `<template class="CustomWidget" parent="AdwWindow">` | `lsof.ui:3`, `memmaps.ui:3`, `openfiles.ui:3` |
| P43 | **Helper objects in template** — Non-widget objects like `GSignalGroup`, custom `GsmColumnViewPersister` alongside the main widget in a template | `disks.ui:245–252` |

### Pango Markup

| # | Pattern | Files |
|---|---|---|
| P44 | **Bold label via Pango attributes** — `<attributes><attribute name="weight" value="bold"/></attributes>` | `interface.ui:99,149,201,233` |

---

## 3. Best Code Examples by Pattern

### Window Architecture

| Pattern | Best Example | Why |
|---|---|---|
| Main app window (P1) | `interface.ui:5–49` | Complete `AdwApplicationWindow` → `AdwToolbarView` → `AdwHeaderBar` with search button, view switcher, and menu button |
| View switching (P2) | `interface.ui:15–49` | `AdwViewSwitcher` bound to `AdwViewStack` with 3 pages — best real-world example |
| Modal sub-window (P3) | `lsof.ui:3–17` | Full pattern: `AdwWindow` template with `modal`, `destroy-with-parent`, `AdwToolbarView`, `AdwHeaderBar` |

### Preferences

| Pattern | Best Example | Why |
|---|---|---|
| Preferences dialog (P5) | `preferences.ui:30–143` | Complete 3-page preferences with groups, spin rows, switch rows, and GtkScale row |
| AdwSpinRow (P6) | `preferences.ui:18–21` | Clean: `climb-rate=1`, `digits=2`, `use-underline` |
| AdwSwitchRow (P7) | `preferences.ui:86–88` | Shows `use-underline` mnemonic with `_` prefix |

### Property Dialogs

| Pattern | Best Example | Why |
|---|---|---|
| Read-only property rows (P8) | `procproperties.ui:20–32` | `AdwPreferencesGroup` → `AdwActionRow` + `GtkLabel` with `selectable` + class `numeric` |
| Subtitle-selectable rows (P9) | `procproperties.ui:142–147` | `AdwActionRow` with `subtitle-selectable`, CSS classes `property numeric` |

### ColumnView (GTK4 List Pattern)

| Pattern | Best Example | Why |
|---|---|---|
| Sortable ColumnView (P11, P12) | `disks.ui:12–34` | Full setup: `GListStore` → `GtkSortListModel` → `GtkSingleSelection` → `GtkColumnView`, sorter binding, `GtkStringSorter` with expression |
| BuilderListItemFactory (P13) | `disks.ui:46–54` | Inline CDATA `GtkListItem` template with `GtkImage` + `GtkLabel`, `<binding>` with `<lookup>` |
| ColumnView with filter (P14) | `lsof.ui:69–88` | `GtkFilterListModel` wrapping sort model, `GtkStringFilter` bound to search entry and case checkbox |
| Closure formatting (P15) | `memmaps.ui:66–69` | `<closure type="gchararray" function="format_offset">` for VM Start column |
| GtkLevelBar in column (P16) | `disks.ui:326–331` | `GtkLevelBar` with bound `value` property inside a list item |

### Search & Filter

| Pattern | Best Example | Why |
|---|---|---|
| Search bar toggle (P19) | `lsof.ui:35–40` | `GtkSearchBar` bidirectionally bound to `GtkToggleButton` with `GtkSearchEntry` + `GtkCheckButton` inside |
| Filter with search entry (P20+P14) | `lsof.ui:44–45` + `lsof.ui:72–79` | `GtkSearchEntry.text` bound to `GtkStringFilter.search` |

### Dialogs & Overlays

| Pattern | Best Example | Why |
|---|---|---|
| AdwAlertDialog (P29) | `renice.ui:3–42` | Complete: `responses` with `appearance="destructive"`, `extra-child` containing `GtkBox` → `GtkLabel` + `GtkScale` + status label, `default-response` |
| ActionBar with destructive button (P23) | `interface.ui:353–376` | `GtkRevealer` → `GtkActionBar` with `GtkButton.destructive-action` + `GtkShortcutController` |
| Set Affinity dialog (P10+P8) | `setaffinity.ui:3–55` | `AdwWindow` → `AdwToolbarView` with header bar cancel/apply buttons, `GtkListBox` of `AdwSwitchRow` |

### Menus & Shortcuts

| Pattern | Best Example | Why |
|---|---|---|
| Process popup menu (P28) | `menus.ui:72–120` | Most complex: `<submenu>` for Priority with `<section>` groups, typed `target` attributes |
| Shortcuts dialog (P30) | `shortcuts-dialog.ui:3–99` | Complete 6-section shortcuts dialog with accelerators and action-names |
| Escape-to-close shortcut (P37) | `lsof.ui:224` | `<GtkShortcut trigger="Escape" action="action(window.close)"/>` |
| Managed scope shortcut controller (P36) | `lsof.ui:224–238` | `GtkShortcutController` child of template with `scope="managed"` |

### Styling

| Pattern | Best Example | Why |
|---|---|---|
| CSS class on widget (P39) | `procproperties.ui:28` (numeric), `memmaps.ui:50` (numeric+monospace), `setaffinity.ui:55` (boxed-list) | Multiple inline `<style><class name="..."/></style>` examples |
| Pango bold label (P44) | `interface.ui:101–105` | `<attributes><attribute name="weight" value="bold"/></attributes>` on a `GtkLabel` |

### Bindings

| Pattern | Best Example | Why |
|---|---|---|
| Bidirectional binding (P31) | `interface.ui:36–39` | `bind-source="search_button"` `bind-property="active"` `bind-flags="bidirectional"` |
| Chained lookup (P32) | `disks.ui:46–48` | `<lookup name="item">GtkListItem</lookup>` → `<lookup name="icon" type="GsmDisk">` |
| Closure binding (P33) | `disks.ui:147–150` | `<closure type="gchararray" function="format_percentage">` |
| sync-create binding (P35) | `disks.ui:250` | `bind-flags="sync-create"` for `GSignalGroup.target` bound to widget root |
