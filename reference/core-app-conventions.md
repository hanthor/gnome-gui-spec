# Core-app conventions (the GNOME "house style")

Measured 2026-12 from upstream main of ten core apps; per-app evidence with `path:line` is in
[core-apps/](core-apps/): [settings](core-apps/settings.md) (control-center @ 4468c16), [files](core-apps/files.md) (nautilus @ 5c15a88),
[text-editor](core-apps/text-editor.md) (@ 9f4e961), [calendar](core-apps/calendar.md) (@ 9ba859e), [console](core-apps/console.md) (@ cc9628b),
[loupe](core-apps/loupe.md) (@ caf0713), [software](core-apps/software.md) (@ 9798c89), [contacts](core-apps/contacts.md) (@ e4ea76b),
[clocks](core-apps/clocks.md) (@ cb6f572), [calculator](core-apps/calculator.md) (@ ddc4b79). "n/10" = how many of these apps show the
pattern. The HIG gives **no numbers** for window sizes, sidebar widths, spacing or dialog sizes (checked in `reference/hig/`); these
values are practice, not rules. Confidence: **High** = 6+ apps agree or source default; **Med** = 3-5; **Low** = 1-2 (do not generalize).

## Numbers that recur

| What | House value | Evidence | Conf. |
|------|-------------|----------|-------|
| Window min width | `width-request: 360` | explicit in Files, Text Editor, Calendar, Console, Loupe, Software, Contacts, Clocks; Calculator via BreakpointBin 360; Settings leaves the libadwaita default | High |
| Window min height | `294` (HIG: "scale down to 360x294", `hig/adaptive.md`) | Files, Console, Loupe, Clocks = 294; outliers Contacts 240, Software 400, Calendar 600, Calculator 616 | Med |
| Default size | content-driven: 600x498 (Loupe), 700x520 (Text Editor), 800x600 (Calendar, Contacts), 870x690 (Clocks), 890x550 (Files), 980x640 (Settings), 1200x800 (Software); Console none | per-app files §1 | Low (no norm) |
| Sidebar-collapse breakpoint | `max-width: 550sp`-`600sp` (550 Settings, Software; 560 Contacts; 590 Loupe; 600 Clocks); outliers 500 Text Editor, 682 Files, 1000/700 Calendar | per-app §1 | High |
| Breakpoint count | 1 per app (Loupe 2, Calendar 2-3) | | High |
| Split-view widths | leave libadwaita defaults `min 180 / max 280 / fraction 0.25` (Settings, Calendar); override only fraction (Files 0.2); Contacts 0.3 / 260 / 360; Loupe properties min 255 | settings §3, files §3, contacts §3, loupe §3 | Med |
| Page content clamp | `AdwClamp` max 500 (Contacts sheet, search bars), 700 (Calculator), 800 (Calendar list), 860 (Software details), 1000 (Software overview); Settings panels use `AdwPreferencesPage` (its own clamp) | | Low |
| Margins / box spacing | **12** (dominant margin in Settings, Software, Contacts, Clocks, Text Editor, Loupe, Calendar), **6** (inner spacing), **18** (grid/popover/outer), **24** (section gap) | per-app §4 | High |
| Off-scale values also present | 3, 4, 8, 9, 10, 14 (Software flowboxes), 16, 17, 26, 32 | per-app §4 | (fact) |
| Corner radii in custom CSS | 9px rows/pathbar (Files, Text Editor), 12px cells/OSD (Files, Loupe), 6px (Calendar events, Settings previews) | files §4, text-editor §4, loupe §4 | Low |
| Avatar / icon sizes | list avatar 48, profile 128 (Contacts); app icons 48/64/128 (Software); grid icons 48/64/96/168/256 and list 16/32/64 (Files) | | Low |
| Dialog `content-width` | 400-700 (Settings 29 dialogs: 500 most common; Software 640x576; Software prefs 610; Contacts 400; Clocks 400/520; Calendar editor 700x1000) | | Med |

## Patterns

- **One primary menu**, `open-menu-symbolic`, last in the header end (10/10). Order of items, one trailing group: `Preferences`, `Keyboard Shortcuts`, `Help`, `About <App>` (Files, Contacts, Calculator have all four).
- **Preferences = `AdwPreferencesDialog` with ONE `AdwPreferencesPage`** (Files, Text Editor, Software, Console, Calculator, Contacts: 6/6 of the apps that have one); 3-8 groups; groups usually titled with bare nouns, descriptions rare (Settings: ~13 of 258 groups). Rows: `AdwSwitchRow` and `AdwComboRow` dominate, then `AdwActionRow`, `AdwSpinRow`; destructive reset = `AdwButtonRow` with `destructive-action` (Text Editor).
- **Settings-style app** = `AdwNavigationSplitView` + one `AdwPreferencesPage` per panel under `AdwToolbarView` with an *empty* `AdwHeaderBar` (title from the page) (settings §2).
- **Alert dialogs**: question-form heading ending in `?` (all 7 apps where measured: Settings, Text Editor, Loupe, Console, Contacts, Calendar, Calculator; "Close Window?", "Clear File History?", "Save Changes?", "Modify Multiple Events?", "Close All?"), `default-response` and `close-response` = cancel, the committing response `destructive` when it destroys data.
- **Empty states**: `AdwStatusPage` = icon + Title Case title + at most one short sentence + optional `pill suggested-action` button (Text Editor, Loupe, Clocks, Files, Settings). Inside lists, `compact` (Settings, Calendar). Loading = `AdwSpinner` (never `GtkSpinner`: Software has one stale `GtkSpinner`).
- **Adaptive**: breakpoint at 550-600sp collapses a split view or reveals an `AdwViewSwitcherBar`; header switcher at `policy: wide` (Software, Clocks) and the same switcher at the bottom when narrow. Multi-layout via `AdwMultiLayoutView` (Loupe, Text Editor, Calculator).
- **Search**: a `GtkToggleButton` with `edit-find-symbolic` + `GtkSearchBar` > `GtkSearchEntry` (Settings, Software, Console, Calendar; `AdwClamp` 500 around the entry in Software and Console). Files uses its own bundled `nautilus-edit-find`.
- **Typography**: stock classes only, no pixel sizes, except display text (Clocks, Calculator) and terminals. Section/list headers `heading`; page titles `title-1`..`title-4` (`title-1` for hero names: Contacts, Software); secondary text `caption` + `dimmed`; numbers `numeric` (Files, Clocks, Console, Loupe, Calendar). Rows use `property` for value-below-title.
- **`dim-label` is still common**: 6/10 apps (Settings 55, Software 24, Text Editor, Contacts, Console, Loupe) vs `dimmed` in 4/10 (Files 15, Calendar 10, Clocks, Loupe). Calendar still has one `large-title`. Loupe's `meson.build:15` requires libadwaita >= 1.8.0 yet its `image_view.ui:143,167` still use `dim-label` (the lint rule flags this, see `scripts/lint-app.sh`). Upstream deprecated both; new code uses `dimmed`/`title-1` ([tokens/style-classes.md](../tokens/style-classes.md)).
- **Icons**: stock symbolic names for everything shared (`open-menu`, `edit-find`, `list-add`, `go-previous/next`, `view-more`, `document-edit`, `edit-delete`/`user-trash`, `window-close`, `sidebar-show`, `info-outline`); app-specific glyphs ship in the app's own resources (Settings' panel icons, Files' `nautilus-*`, Software `software-*`, Loupe crop/aspect). Verify any other name with `scripts/check-icons.sh`.
- **Shortcuts**: 10/10 define an `AdwShortcutsDialog` (verified by class name in each shortcuts file); F10 is listed in Software, Calendar, Contacts, Clocks, Calculator and Loupe. Zoom is Ctrl+plus/minus/0 (Files, Text Editor, Calendar, Loupe, Console).
- **Custom CSS stays small** and uses variables (`--dim-opacity`, `--accent-color`, `--view-bg-color`); the exceptions are Software's category gradients and Files' `#959595` selection accent.

## HIG vs practice

| HIG says | Practice | Evidence |
|----------|----------|----------|
| Primary menu holds Preferences, Keyboard Shortcuts, **Help**, About at the end (`hig/menus.md:50-57`) | Help is missing in Text Editor, Software, Calendar, Console (4/9 with a menu) | text-editor §7, software §7, calendar §7, console §7 |
| Minimum size 360x294 (`hig/adaptive.md`) | height-request 600 (Calendar), 616 (Calculator), 400 (Software) | calendar §1, calculator §1, software §1 |
| Header bars avoid label-only buttons (`hig/header-bars.md:30-40`) | Text Editor puts a text `_Open` menu button at the header start | text-editor §2 |
| Header capitalization capitalizes verbs, "is" included (`hig/writing-style.md`) | "Folder is Empty" (Files), "Airplane Mode is On" (Settings); Contacts alert "Discard changes?" is sentence case | files §8, settings §8, contacts §7 |
| Replace is Ctrl+H (`hig/keyboard-shortcuts.md:44`) | Files uses Ctrl+H for Show Hidden Files; Text Editor matches the HIG | files §9, text-editor §9 |
| Copy/Paste are Ctrl+C / Ctrl+V (`keyboard-shortcuts.md:35-36`) | Console uses Shift+Ctrl+C/V (terminal convention) and Shift+Ctrl+F11 for fullscreen | console §9 |
| A view should have only one suggested or destructive button (`hig/buttons.md`) | Calendar's event editor shows `_Done` (suggested) and `_Delete Event` (destructive) together | calendar §7 |
| View switcher moves to the bottom only when narrow (`hig/view-switchers.md:18`) | Calendar keeps its switcher in a bottom `ActionBar` at all widths | calendar §2 |
| Navigation = `AdwNavigationView`/`SplitView` (deprecated: `AdwLeaflet`, since 1.4) | Software still nests two `AdwLeaflet`s | software §2 |
| `.dimmed` replaces `.dim-label` (libadwaita 1.7) | 6/10 core apps still ship `dim-label` | per-app §5 |
| Primary menu above the sidebar list when there is a sidebar (`menus.md:46`) | Matches: Settings, Contacts, Files | settings §2, contacts §2, files §2 |

## Gaps to treat as unverified

Calendar sidebar width (libadwaita defaults assumed), sidebar icon pixel sizes (GtkImage default 16 assumed), icon `pixel-size` audit for Text Editor/Calendar/Clocks/Calculator, dialog sizes for Files and Contacts crop dialogs. Per-app comparisons with the HIG mirror outside the table above were not performed.
