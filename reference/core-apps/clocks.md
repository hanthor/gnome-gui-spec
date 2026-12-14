# Clocks (org.gnome.clocks) core-app facts
> Measured from https://gitlab.gnome.org/GNOME/gnome-clocks.git @ cb6f572, 2026-12-14. Vala + GtkBuilder XML (.ui); CSS data/css/gnome-clocks.css. Paths repo-relative.

## 1. Window
- `width-request` 360, `height-request` 294 (`data/ui/window.ui:5-6`); `hide-on-close` True (`:4`).
- Default size from GSettings `size` default (870, 690) (`data/org.gnome.clocks.gschema.xml.in:49-50`), applied `src/window.vala:166`.
- Breakpoint `max-width: 600sp`: switcher_bar `reveal=True`, header title-widget unset (`window.ui:10-12`).

## 2. Structure
- AdwApplicationWindow > AdwToastOverlay > AdwNavigationView: main page (AdwToolbarView: ClocksHeaderBar top, AdwViewStack, AdwViewSwitcherBar bottom), world subpage (standalone), alarm-ringing subpage (`can-pop: False`) (`window.ui:21-110`).
- Header: AdwViewSwitcher in title slot (`policy: wide`, `header-bar.ui:22-25`); start: contextual "new" button (list-add-symbolic); end: primary menu (open-menu-symbolic).
- Stack pages (all `use-underline`): world (globe-symbolic), alarm (alarm-symbolic), stopwatch (stopwatch-symbolic), timer (timer-symbolic) (`window.ui:41-80`).

## 3. Sidebar/navigation
No sidebar. View switcher (header, wide) swaps to bottom switcher bar below 600sp. Not found in source: sidebar widths.

## 4. Spacing
| Value | Where |
|---|---|
| 18 top/bottom, 12 start/end | boxed-list margins in world, alarm, timers lists (`world-face.ui`, `alarm-face.ui`, `timer-face.ui` listbox) |
| 18 / 12 | stopwatch scroll content margin top/bottom 18; laps list margins 12 (`stopwatch-face.ui`) |
| 26 | timer setup box spacing (`timer-face.ui`) |
- AdwClamp wraps lists; stopwatch laps clamp `maximum-size` 380 (`stopwatch-face.ui`). `.large-button { padding: 6px }` (`gnome-clocks.css:3-5`).

## 5. Typography & style classes
- Custom CSS sizes: `.alarm-time` 2.5em/300; standalone label 6em/300 (small: 4em); ringing title 1.5em bold; alarm setup time 32pt; timer label 48pt; spinbutton 42pt; `.timer-countdown` 40pt/300; stopwatch labels 70px (ms 50px), weight lighter/300, running seconds+ms use `var(--accent-color)`; `.clock-time` 2em with pill radius 1em and 25% `--pill-color` bg (`gnome-clocks.css:8-130`).
- Stock classes: `numeric` (all time labels), `dimmed`+`caption` (alarm repeat text, `alarm-row.ui:52-53`), `heading` (alarm name), `boxed-list`, `suggested-action`, `pill`, `circular`, `flat`, `large-button`, `destructive-action` for delete.
- Day/night world-clock pill colors: `--blue-3` (night), `--orange-3` (naut/astro), `--yellow-5` (civil/day) (`gnome-clocks.css:118-126`).

## 6. Icons
globe-symbolic, alarm-symbolic, stopwatch-symbolic, timer-symbolic, list-add-symbolic, open-menu-symbolic, edit-delete-symbolic, user-trash-symbolic, media-playback-start/pause-symbolic, view-refresh-symbolic; empty pages: globe-centered-symbolic, alarm-centered-symbolic.

## 7. Preferences/dialogs/menus
- No preferences. Primary menu (single section): _Keyboard Shortcuts, _Help, _About Clocks (`header-bar.ui:4-17`).
- AdwDialogs: world location 400x540 (`world-location-dialog.ui:5-6`); alarm setup 520x580 (`alarm-setup-dialog.ui:4-5`) with AdwPreferencesGroups (AdwEntryRow name, AdwActionRow sound, 2 AdwComboRow ring/snooze, delete group). No AdwAlertDialog use found in `src/`.
- Alarm ringing is a navigation page, not a dialog.

## 8. Empty/loading states
- World: AdwStatusPage icon `globe-centered-symbolic`, button "_Add World Clock..." (`suggested-action pill`, `can-shrink`) (`world-face.ui`). Alarm: `alarm-centered-symbolic`, "Add A_larm...". Title/description text: not set in the .ui (icon + button only). Timer/stopwatch have no empty pages.

## 9. Shortcuts (`data/ui/shortcuts-dialog.ui`)
Alt+1..4 switch tabs (world/alarm/stopwatch/timer); F10 main menu; Escape closes/cancels dialogs. Ctrl+N new (`win.new`), F1 help, Ctrl+W close, Ctrl+Q quit, Ctrl+Alt+PgUp/PgDn navigate back/forward (`src/application.vala:109-114`).

## 10. Deviations from the HIG
- Time displays use hand-set pixel/pt font sizes (70px, 48pt, 42pt) rather than `title-N`/`large-title` classes (`gnome-clocks.css:36-75`); HIG typography page mirrors only presets: unverified file.
- Empty status pages have no title/description, only icon + pill button (`world-face.ui`).
- Uses both a header-bar switcher and a bottom bar via breakpoint, consistent with HIG adaptive switcher guidance (no deviation).
