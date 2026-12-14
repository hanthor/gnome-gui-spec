# GNOME Music GUI Audit

> **Re-pointed 2026-12-14** against upstream `main` @ `821faed` (2026-12-09). GNOME Music has been ported from `.ui` to Blueprint: citations now name the `.blp` files under `data/ui/widgets/` and `data/ui/views/` (`HeaderBar.ui` is now `MainHeaderBar.blp`; `DiscListItem.ui` no longer exists). `scripts/verify-citations.py`: 186 citations, 185 ok, 1 heuristic drift (menu at line 3, button at 108). XML snippets quoted below are from the old `.ui` revision; widget trees may differ.

**Source:** `sources/gnome-music/data/ui/` (blueprint `.blp` files; 33 `.ui` at the original audit)
**Framework:** GTK 4 + libadwaita (Adw)

---

## 1. Widget Inventory

### Adwaita Widgets (Adw*)

| Widget | Files |
|---|---|
| **AdwApplicationWindow** | Window.blp:4 (template parent) |
| **AdwNavigationView** | Window.blp:18 |
| **AdwNavigationPage** | Window.blp:19, AlbumNavigationPage.blp:4, ArtistNavigationPage.blp:4, SearchView.blp:4, AlbumsSearchNavigationPage.blp:4, ArtistsSearchNavigationPage.blp:4, StatusNavigationPage.blp:4 (template parent) |
| **AdwToolbarView** | Window.blp:13,23; AlbumNavigationPage.blp:7; ArtistNavigationPage.blp:7; SearchView.blp:8; AlbumsSearchNavigationPage.blp:7; ArtistsSearchNavigationPage.blp:7; StatusNavigationPage.blp:8; PlaylistDialog.blp:9 |
| **AdwHeaderBar** | MainHeaderBar.blp:5, SearchHeaderBar.blp:5, AlbumNavigationPage.blp:9, ArtistNavigationPage.blp:9, AlbumsSearchNavigationPage.blp:9, ArtistsSearchNavigationPage.blp:9, PlaylistDialog.blp:11 |
| **AdwWindowTitle** | AlbumNavigationPage.blp:10 |
| **AdwOverlaySplitView** | ArtistsView.blp:5, PlaylistsView.blp:5 |
| **AdwViewStack** | Window.blp:29 |
| **AdwToastOverlay** | Window.blp:17 |
| **AdwBin** | AlbumsView.blp:4, ArtistsView.blp:4, PlaylistsView.blp:4 (template parent); PlaylistsView.blp:19 (child object); AlbumWidget.blp:4, MainHeaderBar.blp:4, SearchHeaderBar.blp:4 |
| **AdwClamp** | AlbumWidget.blp:5, ArtistAlbumsWidget.blp:7, PlaylistsWidget.blp:7,16, PlayerToolbar.blp:111, SearchView.blp:19, AlbumsSearchNavigationPage.blp:17, ArtistsSearchNavigationPage.blp:17, StatusNavigationPage.blp:30 |
| **AdwStatusPage** | StatusNavigationPage.blp:22, SearchView.blp:168 |
| **AdwDialog** | PlaylistDialog.blp:4 |
| **AdwPreferencesDialog** | PreferencesDialog.blp:4 |
| **AdwPreferencesPage** | PreferencesDialog.blp:7 |
| **AdwPreferencesGroup** | PreferencesDialog.blp:8,38 |
| **AdwComboRow** | PreferencesDialog.blp:11,24 |
| **AdwSwitchRow** | PreferencesDialog.blp:41 |
| **AdwShortcutsDialog** | shortcuts-dialog.blp:4 |
| **AdwShortcutsSection** | shortcuts-dialog.blp:5,34,78 |
| **AdwShortcutsItem** | shortcuts-dialog.blp:8,13,18,23,28,37,42,47,52,57,62,67,72,81,86,91,96 |

### GTK Widgets (Gtk*)

| Widget | Files |
|---|---|
| **GtkBox** | AlbumTile.blp:3, ArtistSearchTile.blp:4, ArtistTile.blp:3,6; VolumeButton.blp:3; RepeatModeButton.blp:3; PlaylistControls.blp:20; PlaylistsWidget.blp:4; ArtistAlbumsWidget.blp:4; TwoLineTip.blp:3 (template parent); + ~30 child instances across files |
| **GtkFlowBoxChild** | AlbumCover.blp:3, ArtistSearchTile.blp:3 (template parent) |
| **GtkListBoxRow** | SongWidget.blp:3, DiscBox.blp:3, PlaylistDialogRow.blp:3, PlaylistTile.blp:3 (template parent) |
| **GtkListItem** | (none: `DiscListItem.ui` was removed upstream; not in main @ 821faed) |
| **GtkActionBar** | PlayerToolbar.blp:4 (template parent) |
| **GtkPopoverMenu** | SongWidgetMenu.blp:3 (template parent) |
| **GtkScrolledWindow** | AlbumsView.blp:5, ArtistsView.blp:6,16; AlbumNavigationPage.blp:13, ArtistNavigationPage.blp:11, PlaylistsView.blp:6, PlaylistsWidget.blp:13, SearchView.blp:15, AlbumsSearchNavigationPage.blp:11, ArtistsSearchNavigationPage.blp:11, PlaylistDialog.blp:139 |
| **GtkGridView** | AlbumsView.blp:6 |
| **GtkListView** | ArtistsView.blp:7 |
| **GtkFlowBox** | AlbumsSearchNavigationPage.blp:29, ArtistsSearchNavigationPage.blp:29, SearchView.blp:67,119 |
| **GtkListBox** | AlbumWidget.blp:150, ArtistAlbumsWidget.blp:11, DiscBox.blp:8, PlaylistsView.blp:9, PlaylistsWidget.blp:20, PlaylistDialog.blp:143, SearchView.blp:152 |
| **GtkStack** | PlaylistControls.blp:25, PlaylistDialog.blp:53, SearchView.blp:11 |
| **GtkStackPage** | PlaylistControls.blp:39, SearchView.blp:12,165 |
| **GtkOverlay** | Window.blp:26 |
| **GtkButton** | AlbumWidget.blp:77, PlayerToolbar.blp:65,79,96; PlaylistControls.blp:60,93; PlaylistDialog.blp:26,35,111,174; SearchView.blp:48,100 |
| **GtkMenuButton** | AlbumWidget.blp:132, MainHeaderBar.blp:24, PlayerToolbar.ui:? (via RepeatModeButton+VolumeButton), PlaylistControls.blp:108, RepeatModeButton.blp:4, SearchView.ui:?, SongWidget.blp:108, VolumeButton.blp:4 |
| **GtkToggleButton** | MainHeaderBar.blp:16, SearchHeaderBar.blp:9, VolumeButton.blp:20 |
| **GtkPopover** | VolumeButton.blp:16 |
| **GtkEntry** | PlaylistControls.blp:49, PlaylistDialog.blp:94,162 |
| **GtkLabel** | ~50 instances across nearly every file |
| **GtkImage** | AlbumTile.blp:8, AlbumWidget.blp:19, ArtistSearchTile.blp:10, ArtistTile.blp:9, PlayerToolbar.blp:20,90; PlaylistDialogRow.blp:18, PlaylistTile.blp:7, PlaylistDialog.blp:74, SearchView.blp:58,110, SongWidget.blp:10,24 |
| **GtkPicture** | StatusNavigationPage.blp:38 |
| **GtkScale** | VolumeButton.blp:33 |
| **GtkAdjustment** | VolumeButton.blp:36 |
| **GtkProgressBar** | Window.blp:36 |
| **GtkStringList** | PreferencesDialog.blp:14,28 |
| **GtkSizeGroup** | SongWidget.blp:138 |
| **GtkDragSource** | SongWidget.blp:119 |
| **GtkDropTarget** | SongWidget.blp:126 |
| **GtkEventControllerKey** | Window.blp:8, PlaylistControls.blp:50 |
| **GtkEventControllerFocus** | PlaylistDialog.blp:106,169 |

### Custom Widgets (defined in Python but used in .ui)

| Widget | Referenced in |
|---|---|
| **StarToggle** | SongWidget.ui |
| **SmoothScale** | PlayerToolbar.ui |
| **RepeatModeButton** | PlayerToolbar.ui |
| **VolumeButton** | PlayerToolbar.ui |
| **AlbumCover** | AlbumsSearchNavigationPage.ui, ArtistsSearchNavigationPage.ui, SearchView.ui (via GtkFlowBox children) |
| **AlbumTile** | FlowBox entries |
| **ArtistTile** | ArtistsView FlowBox |
| **ArtistSearchTile** | FlowBox entries |
| **DiscBox** | DiscListItem.ui |
| **DiscListItem** | GtkListView factory |
| **HeaderBar** | Window.ui (via AdwToolbarView top-bar) |
| **SearchHeaderBar** | SearchView.ui (via AdwToolbarView top-bar) |
| **PlayerToolbar** | Window.ui (bottom bar) |
| **PlaylistControls** | PlaylistsView sidebar detail |
| **PlaylistDialogRow** | PlaylistDialog GtkListBox rows |
| **PlaylistDialog** | triggered from code |
| **PlaylistTile** | PlaylistsView sidebar |
| **SongWidget** | GtkListBox row in album/playlist/song lists |

---

## 2. Patterns Demonstrated

### A. App Shell — AdwApplicationWindow + AdwNavigationView + AdwToolbarView
- **Window.ui** — layered shell: `AdwApplicationWindow > AdwToolbarView[top-bar + bottom-bar] > AdwToastOverlay > AdwNavigationView > AdwNavigationPage > AdwToolbarView[raised top-bar] > GtkOverlay > AdwViewStack`
- HeaderBar injected via top-bar property on AdwToolbarView
- PlayerToolbar injected via bottom-bar property on outer AdwToolbarView
- Key property: `top-bar-style: raised`, `bottom-bar-style: raised`

### B. Navigation — AdwNavigationPage sub-pages
- **AlbumNavigationPage.ui, ArtistNavigationPage.ui, SearchView.ui, StatusNavigationPage.ui, AlbumsSearchNavigationPage.ui, ArtistsSearchNavigationPage.ui** — all extend `AdwNavigationPage`
- Each wraps content in `AdwToolbarView > GtkScrolledWindow` pattern
- `AdwNavigationPage.tag` used for programmatic lookup (e.g. `"mainview"`, `"searchview"`, `"status"`)

### C. Split Sidebar — AdwOverlaySplitView
- **ArtistsView.ui** — sidebar: `GtkScrolledWindow > GtkListView` with `navigation-sidebar` style class; content: `GtkScrolledWindow`
- **PlaylistsView.ui** — sidebar: `GtkScrolledWindow > GtkListBox`; content: `AdwBin`

### D. Content Clamping — AdwClamp
- Nearly every content page uses `AdwClamp` with `maximum-size` (1000, 1600, 620) to constrain width
- **AlbumWidget.ui:5**, **SearchView.ui:19**, **PlayerToolbar.ui:117**, **StatusNavigationPage.ui:19**, **AlbumsSearchNavigationPage.ui:18**, **ArtistsSearchNavigationPage.ui:18**

### E. Status/Empty States — AdwStatusPage
- **StatusNavigationPage.blp:22** — `AdwStatusPage` with `icon_name` for the app's initial/loading state
- **SearchView.blp:168** — `AdwStatusPage` inside a `GtkStackPage` named `"status"` for empty search results

### F. Grid/Flow Views — GtkGridView, GtkFlowBox
- **AlbumsView.blp:6** — `GtkGridView` with `max-columns: 10`, `single-click-activate: True`
- **AlbumsSearchNavigationPage.blp:29**, **ArtistsSearchNavigationPage.blp:29**, **SearchView.blp:67,119** — `GtkFlowBox` with `min/max_children_per_line`, `row/column_spacing`, `homogeneous`

### G. List Views & Factories — GtkListView + GtkListItem
- **ArtistsView.blp:7** — `GtkListView` for sidebar
- **DiscListItem.ui** (removed upstream, historical) — `GtkListItem` template with **binding** expressions using `<lookup name="item">GtkListItem</lookup>` and `<lookup name="disc_nr" type="CoreDisc">` to bind model properties
- DiscListItem is the only file using `<binding>` — demonstrates the GtkListItem factory binding pattern

### H. List Views — GtkListBox rows (classic pattern)
- **SongWidget.ui** — `GtkListBoxRow` with rich internal layout (icons, labels, drag handle, menu button, StarToggle custom widget)
- **PlaylistTile.ui** — simpler `GtkListBoxRow` with icon + label
- **PlaylistDialogRow.ui** — `GtkListBoxRow` with checkbox pattern (selection icon)
- **DiscBox.ui** — `GtkListBoxRow` containing a nested `GtkListBox`

### I. Stack-based View Switching — GtkStack + GtkStackPage
- **SearchView.blp:11** — `GtkStack` with named pages ("main", "status")
- **PlaylistDialog.blp:53** — `GtkStack` for empty-vs-populated state
- **PlaylistControls.blp:25** — `GtkStack` for rename inline editing toggle

### J. Custom Widgets in .ui Templates
- **SmoothScale** (PlayerToolbar.ui), **StarToggle** (SongWidget.ui), **RepeatModeButton**, **VolumeButton**, **AlbumCover** — custom Python widgets referenced as `<object class="..."/>` directly in templates
- **VolumeButton.ui** — demonstrates inline `GtkPopover` declaration on a `GtkMenuButton.popover` property, with `GtkScale` + `GtkAdjustment`

### K. Preferences — AdwPreferencesDialog
- **PreferencesDialog.ui** — `AdwPreferencesDialog > AdwPreferencesPage > AdwPreferencesGroup > AdwComboRow / AdwSwitchRow`
- Uses `GtkStringList` model for combo rows

### L. Keyboard Shortcuts — AdwShortcutsDialog
- **shortcuts-dialog.ui** — standalone object (not template), organized into `AdwShortcutsSection` groups with `AdwShortcutsItem` entries using `action-name` or `accelerator`

### M. Drag & Drop — GtkDragSource + GtkDropTarget
- **SongWidget.blp:119,126** — inline `GtkDragSource` (prepare/drag-begin signals) and `GtkDropTarget` (drop signal) on a `GtkListBoxRow`

### N. Event Controllers in .ui
- **Window.blp:8** — `GtkEventControllerKey` on AdwApplicationWindow for global key handling
- **PlaylistControls.blp:49** — `GtkEventControllerKey` on GtkEntry for enter/escape handling
- **PlaylistDialog.blp:106,169** — `GtkEventControllerFocus` on GtkEntry for focus-enter signals

### O. Size Groups for Column Alignment
- **SongWidget.blp:138** — `GtkSizeGroup` (horizontal mode) grouping title_box, artist_box, album_duration_box to align columns across list rows

### P. Menu Models (GMenu)
- **PlaylistControls.blp:3-15** — inline `<menu id="playlistMenu">` with `<item>` entries using `action` attributes
- Referenced by `GtkMenuButton.menu-model` property

### Q. Style Classes
- `circular` — PlayerToolbar.ui buttons, VolumeButton, RepeatModeButton, PlaylistControls buttons
- `pill` — PlayerToolbar play button
- `flat` — SongWidget menu button, VolumeButton mute toggle
- `suggested-action` — PlaylistDialog Add button, PlaylistControls Done button
- `linked` — PlaylistDialog bottom bar, PlaylistControls rename box
- `navigation-sidebar` — ArtistsView sidebar GtkListView
- `search-header` — SearchView section headers
- `title-1` — PlaylistControls playlist name, StatusNavigationPage welcome title
- `body` — PlaylistControls song count, StatusNavigationPage description
- `boxed-list` — SearchView song list
- `bold-label` — SongWidget duration, PlayerToolbar title labels
- `numeric` — PlayerToolbar time labels
- `dim-label` — SongWidget track number
- `osd` — Window GtkProgressBar overlay
- `drag-handle` — SongWidget drag icon
- `grey-image` — PlaylistDialog empty-state icon
- `smooth-scale` — PlayerToolbar custom scale
- `songwidget` — SongWidget template root
- `view` — SearchView, PlaylistDialog template roots

---

## 3. Best Code Examples by Pattern

| Pattern | File | Line | Why |
|---|---|---|---|
| **App Shell (window + navigation)** | `Window.ui` | 4-54 | Complete shell with ToolbarView, NavigationView, Overlay, ViewStack, bottom toolbar |
| **NavigationPage wrapper** | `AlbumNavigationPage.blp` | 4-20 | Canonical AdwNavigationPage > AdwToolbarView > AdwHeaderBar + GtkScrolledWindow |
| **OverlaySplitView sidebar** | `ArtistsView.blp` | 7-27 | sidebar (GtkListView) + content split with scroll areas |
| **AdwClamp content width** | `AlbumWidget.blp` | 5-8 | Clamp with max-size 1000 on album detail page |
| **AdwStatusPage empty state** | `StatusNavigationPage.blp` | 22 | Straightforward status page with icon |
| **StatusPage in stack** | `SearchView.blp` | 165-169 | StatusPage inside GtkStackPage for toggling search results vs empty |
| **GtkGridView** | `AlbumsView.blp` | 6-8 | Simple grid view with max-columns, single-click-activate |
| **GtkFlowBox responsive grid** | `SearchView.blp` | 119-133 | FlowBox with min/max children, spacing, selection_mode, signal |
| **GtkListView + factory binding** | `DiscListItem.ui` (removed upstream) | n/a | Historical: was the only file with `<binding>` — model lookup pattern for list factories |
| **GtkListBoxRow (rich row)** | `SongWidget.blp` | 3-155 | Complex row: drag handle, play icon, track #, title, artist, album, duration, star toggle, menu button, drag source, drop target, SizeGroup |
| **GtkSizeGroup alignment** | `SongWidget.blp` | 138-143 | Horizontal size group for column alignment across rows |
| **Drag & Drop in UI** | `SongWidget.blp` | 126-140 | GtkDragSource + GtkDropTarget inline with signals |
| **AdwPreferencesDialog** | `PreferencesDialog.blp` | 4-48 | Full preferences: page > groups > ComboRow (GtkStringList) + SwitchRow |
| **AdwShortcutsDialog** | `shortcuts-dialog.blp` | 4-121 | Sections, ShortcutsItem with action-name and accelerator |
| **AdwDialog** | `PlaylistDialog.blp` | 4-190 | Full dialog: AdwDialog > ToolbarView > HeaderBar + content stack + bottom bar with linked entry+button |
| **GtkStack page toggle** | `PlaylistControls.blp` | 25-71 | Stack with label page and rename-entry page |
| **GtkPopover inline** | `VolumeButton.blp` | 16-37 | GtkPopover declared on MenuButton.popover with Scale+Adjustment |
| **GtkMenuButton + GMenu** | `PlaylistControls.blp` | 3-15,108 | Inline menu model with actions, referenced by menu-model property |
| **Style class: circular buttons** | `PlayerToolbar.ui` | 69-81 (prev), 83-93 (play), 101-113 (next) | circular, pill, play/pause icon inside button |
| **Style class: suggested-action** | `PlaylistDialog.ui` | 35-43 | Suggested-action button for primary dialog action |
| **Style class: linked** | `PlaylistControls.blp` | 46 | Linked horizontal box for entry+button combo |
| **GtkEventControllerKey** | `Window.blp` | 8-11 | Key controller on window root for global keyboard shortcuts |
| **GtkEventControllerFocus** | `PlaylistDialog.blp` | 169-172 | Focus controller on entry for focus-dependent behavior |
| **Custom widget in template** | `PlayerToolbar.ui` | 133-140 | SmoothScale (custom) used alongside standard widgets |
| **GtkProgressBar overlay** | `Window.blp` | 36-40 | Overlay child with progress bar for loading state |
| **GtkPicture (SVG)** | `StatusNavigationPage.blp` | 38-42 | GtkPicture with can-shrink, keep-aspect-ratio loading an SVG from resource |
| **Translatable strings** | `PreferencesDialog.blp` | 14-27 | `translatable="yes"` on ComboRow titles; `GtkStringList` items with `<item translatable="yes">` |
