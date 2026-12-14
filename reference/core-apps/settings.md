# Settings (org.gnome.Settings) core-app facts
> Measured from https://gitlab.gnome.org/GNOME/gnome-control-center @ 4468c16, 2026-12-11. Blueprint (.blp) + C. Paths repo-relative.

## 1. Window
- default 980x640 (`shell/cc-window.blp:5-6`); saved size overrides via gschema `window-state` (`shell/cc-window.c:90-97`). No width-request/min size set in source.
- Breakpoint: `max-width: 550sp` -> `split_view.collapsed: true` (`shell/cc-window.blp:9-12`). Only app-level breakpoint.
- Panel-level breakpoints (grep of `panels/**/*.blp`): `max-width: 500sp` x3, `450sp` x2, `420px` x1.

## 2. Structure
- `Adw.ApplicationWindow` > `Adw.NavigationSplitView` (`cc-window.blp:16`)
  - sidebar `Adw.NavigationPage` "Settings" > `Adw.ToolbarView`: top `Adw.HeaderBar` (start: ToggleButton `edit-find-symbolic` "Search"; end: primary MenuButton `open-menu-symbolic` "Main Menu"; no title widget set), top `SearchBar`>`SearchEntry` ("Search settings"), content `ScrolledWindow` (hscroll never) > `CcPanelList`.
  - content `Adw.NavigationPage` > `Adw.NavigationView navigation` holding panels (sub-pages pushed with `navigation.push`).
- Panel template (all panels): `$CcPanel` (= `Adw.NavigationPage`, `shell/cc-panel.blp`) > `Adw.ToolbarView` > `[top] Adw.HeaderBar {}` (empty, title comes from page title) + `content: Adw.PreferencesPage` (`panels/multitasking/cc-multitasking-panel.blp:5-9`, `panels/sound/cc-sound-panel.blp:7-11`, `panels/system/cc-system-panel.blp:5-10`).

## 3. Sidebar / navigation
- Widths NOT overridden: libadwaita defaults min-sidebar-width 180, max 280, fraction 0.25 (`libadwaita/src/adw-navigation-split-view.c` ~925-975). No `sidebar-width-fraction` in `shell/`.
- Sidebar list: `GtkListBox` with style `navigation-sidebar` (`shell/cc-panel-list.blp`, main + search lists). Search placeholder: `Adw.StatusPage.compact` icon `edit-find-symbolic`, "No Results Found" / "Try a different search".
- Row (built in C, `shell/cc-panel-list.c:221-275`): `GtkGrid` margins top/bottom 12, start/end 6, column-spacing 12; col0 `GtkImage` (default icon size), col1 name label (xalign 0, wrap, max-width-chars 40); description label (`dim-label`, max-width-chars 25) hidden by default, only shown in search.
- Separators between groups via row header func (`cc-panel-list.c:449-465`); order (`cc-panel-list.c:336-375`): wifi, network, wwan, mobile-broadband, bluetooth | display, sound, power, multitasking, background | applications, notifications, search, online-accounts, sharing, wellbeing | mouse, keyboard, color, printers, wacom | universal-access, privacy, system, reset-settings.
- System and Privacy are parent panels whose sub-panels (about, datetime, region, users, remote-desktop, secure-shell; privacy pages) are pushed rows (`CcListRow` `show-arrow: true`, `action-name: "navigation.push"`, `system/cc-system-panel.blp:11-48`).

## 4. Spacing (grep counts over `panels/**/*.blp`)
| property | value (count) |
|---|---|
| margin-top/bottom | 12 (31/27), 6 (10/9), 24, 32 (8), 18, 10, 9 |
| margin-start/end | 12 (25/23), 6 (15/17), 24, 18 |
| Box spacing | 6 (22), 12 (21), 24 (11), 10 (7) |
| column-spacing / row-spacing | 12 (6) / 6 (5) |
| Adw.Clamp maximum-size | 400 (most), 192 (1); tightening-threshold 300 / 192 |
| width-request | 100 (16), 300 (5) |
- Custom CSS (`shell/style.css`): `.cc-placeholder-row {padding: 18px}`; `row.illustrated .frame {border-radius: 6px}`; `.drag-handle` colour 40% of window fg; background-preview radius 6px.
- Dialog sizes (`Adw.Dialog content-width`, 29 dialogs): 350-768; most common 500 (x5), 360/420 (x4 each), 400/480 (x3). content-height 200-600; most common 540 (x3).

## 5. Typography & style classes (counts in `panels/**/*.blp`)
`dim-label` 55 (secondary text/values), `flat` 44, `boxed-list` 43 (lists outside PreferencesGroup), `suggested-action` 34, `caption` 21, `destructive-action` 14, `heading` 12, `circular` 12, `pill` 11, `title` 10, `card` 6, `frame` 5, `title-1` 4, `title-2` 4, `compact` 4 (StatusPage), `title-3` 2, `title-4` 2, `boxed-list-separate` 2, `view` 2, `numeric` 1, `warning` 1, `navigation-sidebar` 1 (in panels), `content` 1. No `monospace` in blp.

## 6. Icons
- Panel icons are app-bundled `org.gnome.Settings-<name>-symbolic` (from `Icon=` in `panels/*/gnome-*-panel.desktop.in`): mouse, color, sound, multitasking, appearance (background), notifications, power, sharing, bluetooth, privacy, network, wacom, keyboard, online-accounts, applications, printers, wellbeing, mobile-network (wwan), accessibility, display, region, about, system, time, users, search. Exception: wifi = `network-wireless-symbolic`.
- Common stock icons (blp): `edit-copy-symbolic` 10, `go-next-symbolic` 6+6 (row arrow), `cog-wheel-symbolic` 6, `view-more-symbolic` 5, `list-add-symbolic` 5, `edit-find-symbolic` 5, `go-up/down-symbolic` 3, `document-edit-symbolic` 3, `dialog-warning-symbolic` 3, `adw-external-link-symbolic` 3, `view-refresh-symbolic` 2, `user-trash-symbolic` 2, `edit-delete-symbolic` 2, `list-drag-handle-symbolic` 2, `object-select-symbolic` 2.

## 7. Preferences / dialogs / menus
- Panels use `Adw.PreferencesPage` (96 occurrences, 75 files) not `AdwPreferencesDialog` (0). `Adw.PreferencesGroup` 258 (83 files). 694 `title: _(` lines overall; only ~13 groups carry `description`; 6 use `separate-rows: true`.
- Row types (count/files): ActionRow 142/56, SwitchRow 109/40, ButtonRow 29/18, EntryRow 28/16, ComboRow 20/14, SpinRow 13/6, PasswordEntryRow 11/7, ExpanderRow 8/4. Custom rows in `panels/common/`: CcListRow (ActionRow + dim suffix label + `go-next-symbolic` arrow, `cc-list-row.blp`), CcIllustratedRow, CcSplitRow, CcContentRow, CcDurationRow, CcLanguageRow.
- Header suffix pattern: group `header-suffix` with Box (spacing 24) of level bar + Button (`sound/cc-sound-panel.blp:15-26`).
- `Adw.Dialog` 29 in 28 files; `Adw.AlertDialog` 7 in 5 files, all `default-response: "cancel"`, `close-response: "cancel"`; headings are question form: "Turn Off Hotspot?", "Reset All Shortcuts?", "Clear File History?", "Empty all items from Trash?" (`privacy/usage/cc-usage-page.blp:107-121`).
- Primary menu order (`cc-window.blp:75-90`, one section): _Keyboard Shortcuts (`app.shortcuts`), _Help (`app.help`), _About Settings (`app.about`). No Preferences item.

## 8. Empty states (`Adw.StatusPage`, 43 in 25 files)
- "No Bluetooth Found" / "Bluetooth Turned Off" (`bluetooth-active-symbolic`), "Airplane Mode is On" (`airplane-mode-symbolic`), "No Saved Networks" (`network-wireless-symbolic`), "Wi-Fi Off" (`network-wireless-disabled-symbolic`), "No Wi-Fi Adapter Found" (`network-wireless-no-route-symbolic`), "No Sound Playing" (`org.gnome.Settings-sound-symbolic`), "No Events" (`document-open-recent-symbolic`), "Device Security Unavailable" (`security-high-symbolic`), "No Thunderbolt Support" (`thunderbolt-symbolic`).
- Pattern: Title Case title, short sentence description, `compact` class only inside lists.

## 9. Shortcuts (`shell/shortcuts-dialog.blp`)
General: Ctrl+Q quit, Ctrl+F search, F1 help (`cc-application.c:283-291`); shortcuts-dialog entry exists (accelerator unverified). Panels: Alt+Left / Alt+Right navigate (both titled "Go back to previous panel" - source typo-level quirk, lines 35,41). Search: Escape cancel.

## 10. HIG deviations
- HIG primary menu "above the sidebar list" (menus.md): Settings matches (menu in sidebar header).
- Search button at header start toggling SearchBar in the sidebar: (search.md not compared; unverified).
- Alt+Right titled "Go back" (`shortcuts-dialog.blp:41`): app inconsistency, not HIG.
- Not found in source: sidebar header title widget, min window size, explicit icon pixel-size for sidebar icons (uses GtkImage default 16px; unverified).
