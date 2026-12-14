# Files / Nautilus (org.gnome.Nautilus) core-app facts
> Measured from https://gitlab.gnome.org/GNOME/nautilus.git @ 5c15a88, 2026-12-14. C + Blueprint (.blp, src/resources/ui/) + src/resources/style.css. Paths repo-relative.

## 1. Window
- `NautilusWindow` (Adw.ApplicationWindow): default 890x550, width-request 360, height-request 294, class `view` on the window (src/resources/ui/nautilus-window.blp:122-132).
- One breakpoint `max-width: 682sp` (:241-256): split_view collapsed + show/hide gestures on, sidebar-width-unit px, toolbar shows sidebar button and hides view+history controls, bottom ActionBar revealed (history, view controls, tab button), progress popover-position 2, tab_bar hidden.

## 2. Structure
`AdwToastOverlay > AdwTabOverview (enable-new-tab) > AdwOverlaySplitView` (nautilus-window.blp:135-142):
- sidebar: `AdwToolbarView` [top HeaderBar: start ToggleButton `nautilus-edit-find` "Search Everywhere"; title AdwWindowTitle "Files"; end MenuButton `open-menu-symbolic`] + content `NautilusSidebar` + bottom `.toolbar` Box with progress indicator (:147-184).
- content: `AdwToolbarView`: top `NautilusToolbar`, top `AdwTabBar`, content `AdwTabView`, bottom NetworkAddressBar, bottom ActionBar (narrow only) (:186-235).
- Toolbar HeaderBar (nautilus-toolbar.blp:5-113): start = sidebar toggle (`sidebar-show-symbolic`, narrow only) + history (back/forward `go-previous/next-symbolic`, Box spacing 6); title = Box spacing 6 holding Stack[pathbar | linked location-entry (max-width-chars 88) + `window-close-symbolic` | search] + search ToggleButton `nautilus-folder-search`; end = `NautilusViewControls` AdwSplitButton (icon = current view mode, action `slot.files-view-mode-toggle`, popover = view menu), New Folder button `folder-new-symbolic`.
- Files view: `Adw.Bin > Overlay` with `NautilusFloatingBar` bottom-end, spacing 8 (nautilus-files-view.blp).

## 3. Sidebar/navigation
- `sidebar-width-fraction: 0.2` (nautilus-window.blp:145); min/max not set => libadwaita defaults 180sp / 280sp (libadwaita src/adw-overlay-split-view.c:107-108). Narrow: unit px.
- Implementation: GtkScrolledWindow (hscroll NEVER, vscroll AUTOMATIC) > GtkListBox with class `navigation-sidebar`, single selection (src/nautilus-sidebar.c:3494-3503). Sections (enum nautilus-enums.h:110-115): default locations, bookmarks, cloud, mounts; between sections a plain GtkSeparator header, NO text section headers (nautilus-sidebar.c:324-349).
- Default rows (icons via nautilus-sidebar.c:192-194,703-752): Recent (`document-open-recent-symbolic`), Starred (`starred-symbolic`), Home (`user-home-symbolic`), Desktop optional (`user-desktop-symbolic`), Network (`network-computer-symbolic`), Trash; then bookmarks (+ `bookmark-new-symbolic` placeholder row), cloud, mounts.
- Row (nautilus-sidebar-row.blp:4-61): Revealer > Box: start icon margin-end 8; label hexpand, xalign 0, ellipsize middle, margin-end 2; end icon (margin-end 8); eject button `media-eject-symbolic` (margin-start 4, class `sidebar-button`); AdwSpinner (margins 4, opacity .7). Classes `sidebar-revealer`/`sidebar-button` have NO CSS rule in style.css.
- Path bar (nautilus-pathbar.c:332-333): Box with `linked` + `nautilus-pathbar`; bg = currentColor 10%, radius 9px (style.css:45-48); buttons `.nautilus-path-button`: margin 3px, min-width 8px, radius 7px, vertical padding 0, flat unless hovered (:76-88); "/" separators are dimmed labels; current dir `current-dir`. Undershoot gradients 6px->24px (:59-66). Context menu: Open in New Window / New Tab / Properties (pathbar-context-menu.ui).

## 4. Spacing
| value | where |
|---|---|
| 18 padding + 6 border-spacing | grid gridview (style.css:166-169) |
| 6 padding, 12px radius | grid/list/network cell (:175-178,237-240) |
| 24 / 24 | list columnview left+right padding (:184-188) |
| 16 top, 24 bottom, 8 border-spacing | list rows (:189-194); compact: border-spacing 4, cell padding 3 top/bottom (:196-198,247-250) |
| 9px | row radius (:214), pathbar radius |
| 6 | header title box, history box, emblems box, name-cell content spacing |
| 8 | floating bar spacing; row start-icon margin-end; image-frame margin |
| 3px, radius 12px | `.floating-bar` padding/radius (:121-126) |
| 5px/24px | query-editor menubutton margins/min size (:103-110) |
| 8px padding | network-icon circle (:318-322) |
Icon sizes: grid SMALL 48, SMALL_PLUS 64, MEDIUM 96 (default), LARGE 168, EXTRA_LARGE 256; list SMALL 16 (adds `compact`), MEDIUM 32 (default), LARGE 64 (nautilus-enums.h:23-27,41-43; schema default 'medium' data/org.gnome.nautilus.gschema.xml:197-218; list-view.c:570-576). Grid label: 3 lines, centered, ellipsize middle (nautilus-grid-cell.blp:27-34).

## 5. Typography & style classes (counts across .blp)
`dimmed` 15 (emblems, path labels, pathbar separators), `suggested-action` 12, `property` 12, `flat` 11, `toolbar` 10, `circular` 9, `caption` 7 (path label with `dimmed` in name-cell), `heading` 6, `numeric` 5, `pill` 4, `caption-style` 4, `background` 4, `linked` 3, `boxed-list` 3, `warning` 2, `view` 2, `title-2` 2, `title-3`, `title-4`, `icon-dropshadow` 2, `cutout` 2, `star`, `search`, `compact`, `no-bottom-padding`. Window and content carry `view`. Custom: `.nautilus-image` drop-shadow, `.hidden-file` opacity 0.55 (style.css:324), `.conflict-row` warning bg, `.disk-space-used` accent / `-free` currentColor 15%, `.image-frame`. Rows use accent override `#959595` for selection in list/grid/network (:358-363). Unused-in-CSS: `icon-ui-labels-box`, `column-name-labels-box`.

## 6. Icons
App-specific names (bundled): `nautilus-edit-find`, `nautilus-folder-search`, `nautilus-folder`, `nautilus-user-trash`, `nautilus-starred`, `nautilus-recent`, `nautilus-network`. Standard symbolic: `open-menu`, `sidebar-show`, `go-previous/next`, `window-close`, `folder-new`, `zoom-in/out`, `window-new`, `tab-new`, `media-eject`, `emblem-synchronizing`, `dialog-warning`, `quotation`, `user-home`, `user-desktop`, `network-computer`, `starred`, `document-open-recent`, `bookmark-new` (all `-symbolic`).

## 7. Preferences / dialogs / menus
- `AdwPreferencesDialog` search-enabled, 1 page "General", 4 groups (nautilus-preferences-dialog.blp):
  - "General": SwitchRow "Sort _Folders Before Files"; SwitchRow "_Expandable Folders in List View"; ActionRow "_Action to Open Items" with `AdwToggleGroup` body [Single-Click | Double-Click].
  - "Optional Context Menu Actions" (description present): SwitchRows "Create _Link", "_Delete Permanently".
  - "Performance" (description warning about slowdowns): 3 ComboRows (use-subtitle) "Search in Su_bfolders", "Show _Thumbnails", "_Count Number of Files in Folders".
  - "Date and Time Format" (description): 2 ActionRows "_Simple", "Deta_iled" with CheckButton prefix (radio).
- Primary menu (nautilus-window.blp:4-61): New Window, New Tab, Show All Tabs | Undo, Redo | Preferences, Keyboard Shortcuts, Help, About Files. Items carry `verb-icon`.
- View menu (nautilus-view-controls.blp:4-50): [Icon Size inline zoom-out/in] | Sort (A-Z, Z-A, Last Modified, First Modified, Size, Type, Last Trashed, Recency, Relevance) | Show Hidden Files (Ctrl+H) | Visible Columns… | Captions….
- Tab menu: New Tab, Restore Closed Tab | Move Tab to New Window, Move Left, Move Right | Close Tab, Close Other Tabs (:63-106).
- File context menu (resources/menu/nautilus-files-view-context-menus.ui): sections Open/Open With/Console/Scripts, drive (Mount/Unmount/Eject...), Cut/Copy/Move to…/Copy to…, Rename…/Paste Into Folder/Create Link/Compress…/Set as Background…/Email…/Move to Trash/Delete…/Restore/Remove From Recent/Unstar, Properties last. Background menu: New Folder…, New Document, Open With…, Open in Console | Paste, Paste as Link, Select All | Empty Trash… | Properties.
- Dialogs are blp AdwDialog/AdwAlertDialog families (batch-rename, compress, new-folder, properties window, file-conflict, search-types, captions).

## 8. Empty/loading states (nautilus-files-view.c:3590-3660; AdwStatusPage)
| state | icon | title | description |
|---|---|---|---|
| empty folder | nautilus-folder | Folder is Empty | none |
| trash | nautilus-user-trash | Trash is Empty | none |
| starred | nautilus-starred | No Starred Files | none |
| recent | nautilus-recent | No Recent Files | none |
| network | nautilus-network | No Known Connections | Enter an address to connect to a network location. |
| search (global) | nautilus-edit-find | No Results Found | More locations can be added to search in the settings (+ button) |
| search (local) | nautilus-folder-search | No Results Found | No matches in "%s" (+ search-everywhere button) |
Loading: AdwSpinner in floating bar (`show-spinner` bound to loading) and in name cell.

## 9. Shortcuts (resources/ui/shortcuts-dialog.blp)
Open Return/Ctrl+O; new tab Ctrl+Return; new window Shift+Return; Rename F2; Trash Delete; Delete permanently Shift+Delete; Properties Ctrl+I / Alt+Return; Bookmark Ctrl+D; Zoom Ctrl+plus/minus/0; List view Ctrl+1; Grid view Ctrl+2; Refresh F5/Ctrl+R; Hidden Ctrl+H; Select all Ctrl+A; Select matching Ctrl+S; Back/Forward Alt+Left/Right; Up Alt+Up; Home Alt+Home; Location Ctrl+L, "/" "~"; Search folder Ctrl+F; Search everywhere Ctrl+Shift+F; Console Ctrl+period; Create folder Ctrl+Shift+N; Link Ctrl+M / Ctrl+Shift+M; Alt+0..9 tabs.

## 10. Notable deviations from HIG
- Sidebar uses a GtkListBox `navigation-sidebar` with separators rather than AdwSidebar / section headers (nautilus-sidebar.c:3503; HIG sidebar pages under reference/hig/ not re-read: unverified comparison).
- Path bar is a custom linked widget placed in the headerbar title slot, not a title; AdwWindowTitle only in the sidebar header (nautilus-toolbar.blp:5-21).
- Non-standard hover/selection tuning: forces accent to grey #959595 on views (style.css:358-363).
- Custom `.floating-bar` taken as source for other apps (console style.css:70) - not a libadwaita class.
- Window itself carries `view` class (nautilus-window.blp:130-132).
