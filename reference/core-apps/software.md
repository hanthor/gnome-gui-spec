# Software (org.gnome.Software) core-app facts
> Measured from https://gitlab.gnome.org/GNOME/gnome-software @ 9798c89, 2026-12-11. GtkBuilder XML (.ui) + C (no Blueprint). Paths repo-relative.

## 1. Window
- `AdwApplicationWindow` GsShell: width-request 360, height-request 400, default 1200x800 (`src/gs-shell.ui:31-34`). Inner stack width-request 318 (`gs-shell.ui:105`).
- Single breakpoint: `max-width: 550sp` -> unset `main_header` title-widget, reveal `sidebar_switcher` (bottom ViewSwitcherBar) (`gs-shell.ui:97-101`). Pages also get an `is-narrow` property (installed/updates, `gs-shell.ui` bind).
- Dialog sizes: content-width 640 / content-height 576 (x7 each), 550, 480, 600 (grep over `src/*.ui`); `AdwPreferencesDialog` content-width 610 (`gs-prefs-dialog.ui:6`).

## 2. Structure
- Window > `AdwViewStack stack_loading` > page "main": `AdwToastOverlay` > `AdwLeaflet details_leaflet` (can-unfold False) > `AdwLeaflet main_leaflet` (can-unfold False) (`gs-shell.ui:105-125`). NOTE: AdwLeaflet is the deprecated widget; no NavigationView/SplitView.
- "main" page: `AdwToolbarView`; top `AdwHeaderBar main_header` (start: search ToggleButton `edit-find-symbolic`; end: primary MenuButton `open-menu-symbolic`; title-widget: `AdwViewSwitcher` policy `wide`), top `GtkSearchBar` > `AdwClamp` (max 500, tighten 500) > `GtkSearchEntry` "Search apps" (search-delay 500), content: `GsUpdatesPausedBanner` + `AdwViewStack stack_main`, bottom `AdwViewSwitcherBar` (`gs-shell.ui:131-285`).
- stack_main pages: overview "_Explore" (`software-explore-symbolic`), installed "_Installed" (`software-installed-symbolic`), search (hidden), updates "_Updates" (`software-updates-symbolic`, badge-number bound to counter) (`gs-shell.ui:219-262`).
- "sub" page: header with back button (`go-previous-symbolic`, tooltip "Go back") and title label class `title`; stack_sub: category, extras.

## 3. Navigation
- No sidebar. Top-level nav = ViewSwitcher in header (wide) / ViewSwitcherBar bottom (narrow). Details/category pages pushed via leaflets.
- Overview: scrolled `AdwClamp` max 1000 (tighten 600) > Box margins top 24 / bottom 36 / start-end 12, spacing 6; featured carousel, categories `GtkFlowBox` (row/column-spacing 14), "Editor's Choice" heading (`heading`), curated FlowBox (spacing 14) (`gs-overview-page.ui:29-80`).
- Category tiles: min-width 140, padding 20px 10px, font-weight 900 / larger (`src/style.css` `.category-tile`); iconless variant 130px, padding 10px 15px.
- Summary tile preferred-width 270 (3-column switch) (`gs-summary-tile.ui:8`); inner grid margins 17, column-spacing 14, row-spacing 1; app icon pixel-size 48 (64 variant), badge icon 22 (`gs-summary-tile.ui:58-115`).

## 4. Spacing (grep over `src/*.ui`, count)
| value | where |
|---|---|
| margin start/end 12 (21 each) | page content boxes |
| box spacing 12 (16), 6 (15), 4 (11), 8 (10), 9 (4) | rows, headers |
| row/column-spacing 14 | flowboxes, tiles |
| margin-top 21 (7) | section headings in overview |
| margin 18 (x4-5 per side), 24, 9, 6 | dialogs/details |
| Clamp max 860 / tighten 576 (x16), 1000/600, 600/400, 500/500, 350/350 | details, overview, category, search |
- Custom CSS (`src/style.css`): `.details-page {margin: 24px 0}`; `.origin-rounded-box` radius 999px padding .25em .5em, label 75% weight 600 uppercase; `.category-tile` as above; `gs-summary-tile image.loading-icon` radius 8px; `.review-row > box {margin 12px}`; `.screenshot-image-main` margins 6/12; `.smaller {font-size: smaller}`. Category colour classes use hard-coded gradients (create `#ce8cd7->#2861c6`, develop `#5e5c64`, learn `#2ec27e->#27a66c`, play `#f9e2a7->#eb5ec3->#6d53e0`, socialize `#ef4e9b->#f77466`).

## 5. Style classes (count)
`dim-label` 24, `boxed-list` 23, `heading` 22, `flat` 14, `card` 14 (tiles, context bar, carousel), `title-2` 9, `suggested-action` 9, `subtitle` 8, `circular` 8, `title` 7, `image-button` 6, `title-1` 4 (app name `gs-details-page.ui:102`), `caption` 6 (context-bar sub-labels), `pill` 3, `destructive-action` 3, `warning` 5, `success` 3, `osd` 2, `icon-dropshadow` 6 (app icons), `grey`/`green` (context tile colours), `context-tile` 4, `numeric` not used. Details page: app icon pixel-size 128 (`gs-details-page.ui:73`), 96 (881), section headings `title-2` (lines 414,455,1047).

## 6. Icons
`external-link-symbolic` 7, `org.gnome.Software-symbolic` 5, `go-previous-symbolic` 4, `app-safety-ok-symbolic` 4, `user-trash-symbolic` 3, `dialog-error-symbolic` 3, `app-installed-symbolic` 3, `translations-symbolic`, `package-generic-symbolic`, `info-symbolic`, `go-next-symbolic`, `edit-find-symbolic`, `dialog-warning-symbolic`, `app-info-loading-symbolic`, `action-unavailable-symbolic`, `network-offline-symbolic`, `review-symbolic`, `software-{explore,installed,updates}-symbolic`, `open-menu-symbolic`, `object-select-symbolic`, `webpage-symbolic`, `help-link-symbolic`, `donate-symbolic`, `contact-symbolic`, `community-*-symbolic`, `app-verified-symbolic`, `app-beta-software-symbolic`, `device-support-adaptive-symbolic`. Pixel sizes: 10 (x15), 16 (x14), 24 (x8), 48, 56 (context bar), 64, 96, 128.

## 7. Preferences / dialogs / menus
- Preferences = `AdwPreferencesDialog` (`gs-prefs-dialog.ui:4`), one page, groups: "Software Updates" (header-suffix MenuButton `info-symbolic` with popover, ActionRows automatic/manual), unnamed group with SwitchRow "Automatic Update _Notifications" (subtitle "Notify when updates have been automatically installed"), "Content Filters" with SwitchRows "Only Show _Free Software", "Only Show _Verified Developers" (`gs-prefs-dialog.ui:11-100`). Titles use Title Case + mnemonics.
- Context dialogs (age rating, storage, safety, hardware support, license, translation) = `AdwDialog` > `AdwPreferencesPage` > `AdwPreferencesGroup`s. Others: GsReposDialog, GsReviewDialog, GsInstalledUpdatesDialog, GsDkmsDialog (all `AdwDialog`).
- Primary menu (`gs-shell.ui:1-27`): _Software Repositories (`app.sources`, hidden when disabled) | _Preferences (`app.prefs`) | _Keyboard Shortcuts (`app.shortcuts`) | _About Software (`app.about`). No Help item in primary menu.

## 8. Empty / loading
- `AdwStatusPage`s: "Search for Apps" and "No App Found" (`org.gnome.Software-symbolic`, search page); "No App Data Found" (overview, same icon); "No Repositories" (`org.gnome.Software-symbolic`, repos dialog); "Starting Up" (icon `org.gnome.Software` + `icon-dropshadow`, `gs-loading-page.ui:10-14`); "Loading Updates" / "This could take a while"; "Use Mobile Data?" (`dialog-warning-symbolic`, "Checking for updates when using mobile broadband could cause you to incur charges"); "No Connection" / "Go online to check for updates" (`network-offline-symbolic`); "Error" (`action-unavailable-symbolic`); "No Reviews" / "No reviews were found for this app." (`review-symbolic`); "Unable to Show App Details", "Unable To Perform Search" (`dialog-error-symbolic`); "No Results Found" (`edit-find-symbolic`).
- Spinners: `AdwSpinner` in 10 .ui files (details, row, installed, extras, search, updates, repos, screenshot, installed-updates dialog); `GtkSpinner` in 1 (grep -l).

## 9. Shortcuts (`gs-shell.ui:47-79`, `src/gs-shortcuts-dialog.ui`)
Alt+1/2/3 Explore/Installed/Updates; Ctrl+F search; F10 main menu; Ctrl+, preferences; Ctrl+. software repositories; Alt+F4 / Ctrl+Q close; F5 / Ctrl+R check updates; Ctrl+? shortcuts. Mouse back button 8 (`gs-shell.ui` GestureClick).

## 10. HIG deviations
- HIG navigation.md/adaptive.md: modern apps use NavigationView/SplitView; app uses deprecated `AdwLeaflet` x2 (`gs-shell.ui`) (spinners are already AdwSpinner).
- HIG view-switchers.md: header ViewSwitcher at wide + ViewSwitcherBar narrow: app follows via breakpoint 550sp.
- HIG menus.md "Help" is a standard primary-menu item: Software omits `app.help` (`gs-shell.ui:1-27`); Preferences is present.
- Hard-coded colours/gradients in `style.css` category tiles instead of palette variables (partly uses `@accent_bg_color`, `@blue_4`).
- Not found in source: sidebar widths (no sidebar); `monospace`; AdwAlertDialog count not measured.
