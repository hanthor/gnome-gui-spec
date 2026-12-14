# Text Editor (org.gnome.TextEditor) core-app facts
> Measured from https://gitlab.gnome.org/GNOME/gnome-text-editor.git @ 9f4e961, 2026-12-14. C + GtkBuilder XML (.ui), CSS in src/style.css. Paths repo-relative.

## 1. Window
- Default size 700x520: `src/editor-window.c:1283` (`gtk_window_set_default_size`); session restore may override (`src/editor-session.c:698,729`).
- `width-request` 360: `src/editor-window.ui:6`. Resizable (no override found).
- One breakpoint: `max-width: 500sp` -> `multi_layout.layout-name = narrow`, `open_view.narrow = true` (`src/editor-window.ui:12-14`).
- Wide layout: top header bar + tab bar; narrow layout: AdwBottomSheet-based, bottom toolbar (`.toolbar` box) with Open, tab button, map toggle, menu (`editor-window.ui:337-460`).

## 2. Structure
- AdwApplicationWindow > AdwTabOverview > AdwMultiLayoutView with two AdwLayouts, "wide" and "narrow" (`editor-window.ui:36,53,224,337`).
- Wide: EditorFullscreenBox (top = AdwHeaderBar + tab-bar slot; content = info bar, [tab stack | GtkRevealer(300px properties panel)]; bottom = search bar, statusbar) (`:227-335`).
- Header start: `_Open` GtkMenuButton (text label, popover with open view, tooltip "Recently Used Documents"), then New Tab button; end: leave-fullscreen, primary menu, properties toggle (`:237-280`).
- Title widget: custom vertical box, 12px side margins, `.title` label + `.subtitle` label and "•" modified dot (`:55-110`). Properties panel slot `width-request` 300 (`:309`).
- Content stack: AdwTabView (documents) vs AdwStatusPage (empty) (`:172-205`).

## 3. Sidebar/navigation
- No sidebar. Navigation is AdwTabBar + AdwTabOverview; recent files live in the Open popover (EditorOpenView), not a split view.
- Open-popover list rows: radius 9px, margin 3px 6px, first-child margin-top 6px (`src/style.css:101-107`); row grid margin 3/0/6/3, row-spacing 3, column-spacing 6 (`src/editor-sidebar-row.ui:9-14`).

## 4. Spacing
| Value | Where |
|---|---|
| 12 | title box side margins (`editor-window.ui:59-60`); statusbar margin-start/end (`editor-statusbar.ui:12-13`, plus CSS `padding: 3px 12px` `style.css:157`) |
| 6 | statusbar spacing (`editor-statusbar.ui:9`); modified-dot margin-end (`editor-window.ui:71`); empty recents margins (`editor-open-view.ui:34,37`) |
| 3 | statusbar margin-top/bottom (`editor-statusbar.ui:10-11`); search bar button box spacing (`editor-search-bar.ui:47`) |
| 24 / 36 | empty-recents box spacing / top+bottom margin (`editor-open-view.ui:33,35-36`) |
| 12 / 12 | style-scheme FlowBox column/row spacing, max 4 per line (`editor-preferences-dialog.ui:42-45`) |
- CSS: positionlabel radius 8px, padding 3px 12px, margin 4px (`style.css:177-179`); theme selector buttons 44x44, radius 9999px, margin 9px (`style.css:49,53-54,57`); source map font-size 1.75pt, line-height 5px, padding 13px (`style.css:126,138-139`).

## 5. Typography & style classes
- `.title`, `.subtitle` (title widget, `editor-window.ui:80,98,107`); `.caption` + `.dim-label` (sidebar row path/date, `editor-sidebar-row.ui:53-54,68-69`).
- `.suggested-action` + `.pill` + `.large-button` (empty-page button, `editor-window.ui:193-195`); `.card` + `.preview` (prefs preview, `editor-preferences-dialog.ui:33-34`); `.destructive-action` (Clear History row, `:229-233`).
- `.flat`, `.circular`, `.small-button` (search bar / row buttons); `.toolbar` (narrow bottom bar, search bar rows); `.property`, `.location` (properties panel rows).
- Statusbar `font-family: monospace` (`style.css:155`). Document font via GSettings `use-system-font` / `custom-font`.

## 6. Icons
`tab-new-symbolic`, `open-menu-symbolic`, `info-outline-symbolic`, `view-restore-symbolic`, `folder-symbolic`, `sidebar-show-right-symbolic`, `document-open-recent-symbolic`, `window-close-symbolic`, `go-up-symbolic`, `go-down-symbolic`, `edit-find-replace-symbolic`, `emblem-system-symbolic`, `object-select-symbolic` (CSS), app-specific `text-editor-empty-notebook` (status page). Sizes: default (no pixel-size found in these UI files).

## 7. Preferences/dialogs/menus
- One AdwPreferencesDialog with ONE AdwPreferencesPage and 8 AdwPreferencesGroups (`editor-preferences-dialog.ui:6,12`). Titled groups: Appearance, Line Wrap, Indentation, Behavior; untitled groups: font, display toggles (Grid, Line Numbers, Highlight Line, Overview Map), Spell check, Clear History.
- Row types: AdwSwitchRow, AdwExpanderRow (Custom Font, with GtkSwitch `type="action"`), AdwComboRow (Character), AdwSpinRow (tab/indent width), AdwButtonRow (`.destructive-action`). Subtitles only on Behavior rows ("Apply settings using modelines, editorconfig, or sensible defaults"; "Return to your previous session when Text Editor is started"). Titles use mnemonics (`_`).
- Primary menu (`editor-window.ui:469-590`), sections in order: New Window | Show Open Tabs | Save, Save As..., Discard Changes... | Find/Replace..., Print... | Fullscreen/Leave Fullscreen | Preferences, Keyboard Shortcuts, About Text Editor. Tab menu: Move Left/Right | Move to New Window | Close Other Tabs, Close.
- AdwAlertDialog "Clear File History?" / "This action cannot be undone"; responses `_Cancel`, `_Clear All` (DESTRUCTIVE) (`src/editor-application-actions.c:349-358`). Error alert "Could Not Open File" (`editor-info-bar.c:244`). Info bar uses AdwBanner.

## 8. Empty/loading states
- AdwStatusPage icon `text-editor-empty-notebook`, title "Open a Document", description "Create a new document (Ctrl+N), or open an existing one (Ctrl+O)", button "_New Empty File" `suggested-action pill large-button` (`editor-window.ui:186-203`).
- Open popover with no recents: document-open-recent-symbolic icon in vertical box (`editor-open-view.ui:19-40`). No spinners found in the UI files.

## 9. Shortcuts (`src/shortcuts-dialog.ui`)
Ctrl+N new window; Ctrl+T new doc; Ctrl+O open; Ctrl+K find document by name; Ctrl+S / Ctrl+Shift+S save/save as; Ctrl+F find; Ctrl+H find+replace; Ctrl+W close; F9 properties; Ctrl+Shift+T restore closed tab; Ctrl+PgUp/PgDn tab switch; Ctrl+Shift+PgUp/PgDn reorder; Ctrl+/-/0 zoom; Ctrl+. emoji; Ctrl+Shift+A / X inc/dec number; Insert overwrite; F7 caret; Alt+W wrap (label in prefs, `:136`).

## 10. Deviations from HIG
- Text `_Open` menu button at header start (`editor-window.ui:237-241`); `hig/header-bars.md:30-40` says to avoid label-only header buttons (checked).
- Primary menu has no Help item (`hig/menus.md:50-57` lists it as standard) (checked).
- `.dim-label` (`editor-sidebar-row.ui:54,69`) where libadwaita 1.7+ prescribes `.dimmed` (libadwaita `doc/style-classes.md:791-805`).
- Not found in source: AdwNavigationSplitView, sidebar widths, explicit pixel-size for icons.
