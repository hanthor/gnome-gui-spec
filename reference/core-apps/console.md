# Console (org.gnome.Console) core-app facts
> Measured from https://gitlab.gnome.org/GNOME/console.git @ cc9628b, 2026-12-14. C + GTK XML (.ui) + one style.css. Paths repo-relative.

## 1. Window
- AdwApplicationWindow `KgxWindow`; `width-request` 360, `height-request` 294 (src/kgx-window.ui:64-65). Style class `terminal-window` (:303).
- Default size: no fixed default. New windows pass `default-width/height` = -1 unless "restore-window-size" is on, then last size (src/kgx-application.c:865-889; gschema `last-window-size` default (-1,-1), data/org.gnome.Console.gschema.xml.in:34). Tear-off windows copy the source size (src/kgx-window.c:291-301).
- Breakpoint: one, `max-width: 400px` -> tab_button visible=True, new_tab_button visible=False, tab_bar visible=False (src/kgx-window.ui:296-299).
- Translucency: window `translucent` = settings.transparency AND floating (src/kgx-window.ui:55-62).

## 2. Structure
`AdwApplicationWindow > AdwTabOverview (enable-new-tab) > KgxFullscreenBox` (src/kgx-window.ui:67-84), which holds:
- top bar 1: `AdwHeaderBar` (:125). start: find ToggleButton (`edit-find-symbolic`). title-widget: `AdwWindowTitle` (title = active tab title, fallback "Console"; subtitle = cwd via kgx_file_as_subtitle). end (packing order): Leave-Fullscreen button (only fullscreen), MenuButton, AdwTabButton (hidden by default), New Tab button.
- top bar 2: `AdwTabBar` bound to the pages AdwTabView (:253).
- content: `GtkStack` named pages "content" (KgxPages) / "empty" (KgxEmpty) (:85-121).
- Each tab (src/kgx-tab.ui): AdwToastOverlay > GtkBox > AdwToolbarView (top: GtkSearchBar > AdwClamp max 500 > box spacing 6 [SearchEntry, up, down]; content: GtkStack crossfade 10ms) + `exit_revealer` label (class `exit-info`).
- No sidebar / split view.

## 3. Sidebar/navigation
Not applicable (tabs only). AdwTabView `menu-model` tab-menu: "_Detach Tab" (tab.detach), "_Close" (tab.close) (src/kgx-pages.ui:100-108). Tab default icon `status-regular-symbolic` (kgx-pages.ui:112-114).

## 4. Spacing
| value | where |
|---|---|
| 16 | KgxEmpty box spacing (kgx-empty.ui:6) |
| 6 | search box spacing (kgx-tab.ui:39); font row inner box (preferences .ui:25); `.exit-info` padding; `themeswitcher` padding; font-picker margin (style.css:96,104,154) |
| 3 / 3 | zoom-controls box margin-top/bottom (kgx-window.ui:179-180) |
| 18 | theme switcher spacing (kgx-theme-switcher.ui:9) |
| 6px L/R | `vte-terminal` padding (style.css:65-68) |
| 12 | error-details text view margins all sides (kgx-spad.ui:54-57) |
| 24 | spad report button margin-bottom (kgx-spad.ui:94); `.drop-highlight` margin (style.css:171) |
| 3px 8px, margin 4, radius 8 | `.floating-bar` status label, copied "from nautilus" (style.css:70-78) |
| 8 | `.drop-highlight` radius |
| 2px / 17px | theme check badge padding / radius (style.css:110-111) |
| 24x24 min (+12 pad) | theme swatch radio (style.css:125-127) |
Other: AdwSpinner 32x32 (kgx-empty.ui:35-36); logo pixel-size 128 (kgx-empty.ui:16); revealer crossfade 1000ms.

## 5. Typography & style classes
- `circular`+`flat` on zoom-out/in buttons; `flat`+`numeric` on zoom % button (width_chars 5) (kgx-window.ui:187-200).
- `numeric`: floating status label (kgx-pages.ui:68), paste AlertDialog (kgx-paste-dialog.c:142).
- `dim-label`: custom-font value label (preferences .ui:44). `flat`: copy button (kgx-spad.ui:37).
- `boxed-list` + `process-list` on close-dialog process list (kgx-close-dialog.c:190-191); `.process-list row .title` is `monospace`, header min-height 0 (style.css:95-101).
- `suggested-action` on font-picker confirm (kgx-font-picker.ui:33); `frame`+`view` on font list (:138-139). `view` on SearchBar (kgx-tab.ui).
- `error` on exit label (kgx-tab.c:538); `background` (kgx-tab.ui); `.error-message` font-size 0.95em (style.css:179).
- Window state classes: `.root` (accent-red), `.remote` (accent-purple), `.playbox` (accent-blue) tint headerbar via oklch (style.css:32-45); `.bell` 0.5s ease-out flash (:61); `.devel`.
- No title-N / heading / caption classes used.

## 6. Icons
`edit-find-symbolic`, `open-menu-symbolic`, `tab-new-symbolic`, `view-restore-symbolic`, `zoom-in-symbolic`, `zoom-out-symbolic`, `go-up-symbolic`, `go-down-symbolic`, `go-next-symbolic`, `theme-check-symbolic` (app-bundled), `org.gnome.Console-symbolic` (128px), `status-regular/remote/playbox/privileged-symbolic`, `bell-outline-symbolic` (kgx-icon-closures.h:36-53), `edit-copy-symbolic`, `emblem-ok-symbolic` (kgx-spad.c:34-35), `external-link-symbolic`.

## 7. Preferences / dialogs / menus
- Preferences: `AdwPreferencesDialog` with ONE `AdwPreferencesPage` "General" (src/preferences/kgx-preferences-window.ui:4-7), 3 groups:
  - "Font": AdwSwitchRow "Use _System Default"; AdwActionRow "Custom _Font" (suffix dim-label + `go-next-symbolic`, opens custom picker).
  - "Behavior": AdwSwitchRow "_Unlimited Scrollback"; AdwSpinRow "_Scrollback Lines" (0..800000, step/page 1000, digits 0).
  - "Terminal Bell" (description "Control how alerts are indicated"): AdwSwitchRows "Play _Sound", "_Visual Effects".
  - Group titles are bare nouns, only one group has a description.
- Primary menu (kgx-window.ui:4-47), sections in order: [theme-switcher custom] | [zoom-controls custom] | New Window | Show All Tabs, Fullscreen | Preferences, Keyboard Shortcuts, About Console. Menu is a GtkPopoverMenu with `custom` children.
- Secondary (window right-click) menu: New Window | Fullscreen, Leave Fullscreen (:270-291).
- Terminal context menu: Open Link, Copy Link Address | Copy, Paste, Select All | Leave Fullscreen | Show in Files (kgx-terminal.ui:6-44).
- AlertDialogs: "Close Window?" / "Close Tab?" with extra-child boxed-list, responses cancel + "C_lose" (DESTRUCTIVE), close-response=cancel (kgx-close-dialog.c:73-83,198-212). Paste: heading "You are pasting a command that runs as an administrator", body "Make sure you know what the command does:\n%s", responses cancel + "_Paste" (DESTRUCTIVE) (kgx-paste-dialog.c:129-140).
- Error Details: `AdwDialog` > AdwToolbarView > AdwHeaderBar + AdwPreferencesPage (kgx-spad.ui:3-13).
- Shortcuts: `AdwShortcutsDialog` (src/shortcuts-dialog.ui).

## 8. Empty/loading states
- No AdwStatusPage. `KgxEmpty`: centered 128px `org.gnome.Console-symbolic` logo (fades in) and AdwSpinner 32x32 (fades in while working), background `--view-bg-color`, text dimmed with `--dim-opacity` (kgx-empty.ui; style.css:84-87).

## 9. Shortcuts (src/kgx-application.c:166-202)
New Window Shift+Ctrl+N; New Tab Shift+Ctrl+T; Close Tab Shift+Ctrl+W; Copy/Paste Shift+Ctrl+C/V; Find Shift+Ctrl+F; Zoom Ctrl+plus / Ctrl+minus / Ctrl+0; Show All Tabs Shift+Ctrl+O; Fullscreen/Unfullscreen Shift+Ctrl+F11 (note: ctrl+shift on F11, not plain F11). Dialog also lists Next/Prev tab Ctrl+PgDn/PgUp, Move tab Shift+Ctrl+PgUp/PgDn, Alt+1..9 / Alt+0 (shortcuts-dialog.ui:63-109).

## 10. Deviations from HIG
- App uses Shift+Ctrl for copy/paste/find/new tab/etc. (kgx-application.c:166-202), the standard terminal convention; HIG page not checked: unverified whether it conflicts.
- Fullscreen on Shift+Ctrl+F11 rather than F11 (kgx-application.c:196-202).
- Zoom is an in-popover custom row, not a separate menu section (kgx-window.ui:11-14).
- Preferences is a single page with no search (kgx-preferences-window.ui:4-7); fine for HIG.
- Hand-rolled CSS recolors headerbar by state using oklch (style.css:33-45) - not a standard libadwaita API.
- Default window size is not declared anywhere (-1 => GTK natural size); not found in source.
