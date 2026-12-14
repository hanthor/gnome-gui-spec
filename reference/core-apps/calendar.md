# Calendar (org.gnome.Calendar) core-app facts
> Measured from https://gitlab.gnome.org/GNOME/gnome-calendar.git @ 9ba859e, 2026-12-14. C + Blueprint (.blp), CSS in src/theme/. Paths repo-relative.

## 1. Window
- `default-width: 800`, `default-height: 600`, `width-request: 360`, `height-request: 600` (`src/gui/gcal-window.blp:6-9`). Note the 600 MIN height. GSettings `window-size` default (768, 600) is restored at `src/gui/gcal-window.c:1261` (`data/org.gnome.calendar.gschema.xml.in:9-10`).
- Breakpoint 1: `max-width: 1000sp` -> `split_view.collapsed = true`, view switcher swaps to narrow InlineViewSwitcher (icons) (`gcal-window.blp:343-350`).
- Breakpoint 2: `max-width: 700sp` -> hides view switcher, prev/next buttons, sidebar button, title widget; hides week+month pages, shows agenda only (`:352-367`).
- Month cell sub-breakpoint `max-width: 120sp` (`src/gui/views/gcal-month-cell.blp:23`); cell min 50x50 (`:19-20`).

## 2. Structure
- AdwApplicationWindow > AdwToastOverlay > GcalDropOverlay (StatusPage "Drop Event Files to Import", icon calendar-month-symbolic, `.compact`) > AdwOverlaySplitView (`pin-sidebar: true`, `show-sidebar: false`) (`gcal-window.blp:143-163`).
- Sidebar: AdwToolbarView, empty AdwHeaderBar, Box(vertical) with GcalDateChooser (`split-month-year: true`) + GcalCalendarList (`:170-186`).
- Content: AdwToolbarView `.view`; top HeaderBar; AdwViewStack (month/week/agenda pages, agenda `visible: false` by default); bottom ActionBar (`:188-338`).
- Header start: sidebar ToggleButton (F9), GcalSyncIndicator; title-widget GcalCalendarNavigationButton (heading label / date popover); end: menu button (primary), search button (`:194-231`).
- ActionBar: start prev/next + "_Today" AdwButtonContent (calendar-today-symbolic); center wide ViewSwitcher (`policy: wide`); end: add event (list-add-symbolic), manage calendars (x-office-calendar-symbolic) (`:285-336`). View switcher is in the bottom bar, not the header.

## 3. Sidebar/navigation
- Sidebar width: not found in source (no sidebar-width-fraction / min/max-sidebar-width set; libadwaita defaults apply: unverified).
- Calendar list: ListBox `selection-mode: none`, class `navigation-sidebar`, inside Adw.Clamp max/tightening 800, ScrolledWindow `hscrollbar-policy: never` (`src/gui/gcal-calendar-list.blp:5-36`). Section headers use `.heading` (`gcal-calendar-list.c:172,186`).
- CSS: `.calendar-list > row` transparent bg, radius 10px; `.calendar-list > list` radius 4px (`src/theme/style.css:55-62`).

## 4. Spacing
| Value | Where |
|---|---|
| 18 | event popover outer margins and spacing (`gcal-event-popover.blp:21-25`) |
| 12 | event popover rows (`:105-106,141-145`); quick-add margins/spacing (`gcal-quick-add-popover.blp:14-16,61-64`); month view header margin-start (`views/gcal-month-view.blp:53-89`) |
| 9 / 6 | quick-add spacing 9 (`:79`); nav label margins 9 (`gcal-calendar-navigation-button.blp:30-31`); month cell box spacing/margins 6 (`gcal-month-cell.blp:38-42`); date chooser grid spacing 6 (`common/gcal-date-chooser.blp:7-8`) |
| 4 / 2 | event content margin 4px (`events.css`: `event widget.content`); weekgrid event margin 1px; week header row-spacing 2 |
- CSS: `--event-border-radius: 6px`, `event` font-size 0.9rem, bg = 25% event color mixed into view bg (`src/theme/events.css:1-12`); edge min-width 6px; past events 10% mix, 60% fg. Date chooser day button 26x26, margin 2px, padding 3px, 10pt (`style.css:155-162`); month label 16pt bold padding 12px; `calendar-view` 10pt; now-strip min-height 2px.

## 5. Typography & style classes
Counts across `src/gui` .blp: flat 13, dimmed 10, circular 8, boxed-list 7, suggested-action 6, heading 6, property 5, view 4, pill 3, numeric 3. Also: `title-4` (event popover title `gcal-event-popover.blp:41`, quick-add `gcal-quick-add-popover.blp:29`), `large-title` (month popover day number `views/gcal-month-popover.blp:29`), `title` (search results `gcal-search-button.blp:127`), `navigation-sidebar` (calendar list), `compact` (status page, entry/list in CSS), `destructive-action` (Delete Event, `gcal-event-editor-dialog.blp:69-77`), `toolbar`, `text-button`. Uses `.dimmed` (not `.dim-label`) for secondary text.

## 6. Icons (symbolic, from .blp)
go-next, calendar-month, calendar-week, calendar-agenda, calendar-today, list-add, go-down/up/previous, pan-start/end/down, edit-find, checkmark-small, changes-prevent, add-reminder, x-office-calendar, window-close, sidebar-show, share, plus-large, open-menu, object-select, map, loupe-large, info-outline, globe, eye-not-looking, external-link, edit, edit-delete, document-edit, clock-alt. No explicit pixel-size audit done.

## 7. Preferences/dialogs/menus
- No preferences dialog. Calendar management: AdwDialog with nav pages built from AdwPreferencesPage/Group (calendars list uses ListBox `.boxed-list`, `calendar-management/gcal-calendars-page.blp:26-32`; edit page has 3 groups).
- Event editor: AdwDialog `content-width: 700`, `content-height: 1000` (`event-editor/gcal-event-editor-dialog.blp:5-6`); AdwNavigationView; HeaderBar with `_Cancel` (start) and `_Done` `suggested-action` (end), title buttons hidden; one AdwPreferencesPage with Summary, Calendar combo, Schedule, Attendees, Reminders, Notes sections, and a final group with AdwButtonRow `_Delete Event` `destructive-action` (`:8-80`). Read-only banner: "This event is in a read-only calendar. It cannot be edited or deleted."
- Time zone dialog 400x540 (`gcal-time-zone-dialog.blp:6-7`); import dialog `follows-content-size` (`importer/gcal-import-dialog.blp:7`).
- Primary menu order (`gcal-window.blp:391-425`): _Synchronize Calendars | _Date & Time Settings..., Weather (submenu, custom widget) | _Keyboard Shortcuts, _About Calendar. No Preferences item.
- AdwAlertDialog "Modify Multiple Events?" with responses _Cancel / _Only This Event / _Subsequent Events / _All Events (`src/utils/gcal-utils.c:875-889`); default/close response set to "cancel" while the id registered is "close" (looks like a source quirk).
- Popovers: event popover (`gcal-event-popover.blp`, scroller max-content-height 350), quick-add (max-content-height 240), search results (max-content 450x400) with `popover > contents { padding: 0 }` (`style.css:47-57`).

## 8. Empty/loading states
- AdwStatusPage: drop overlay only (above) and "Search for a Timezone" with `loupe-large-symbolic` (`gcal-time-zone-dialog.blp:28-29`). Event popover "no events" uses `dimmed no-events` label (`gcal-event-popover.blp:110-111`). Sync state via GcalSyncIndicator in header (spinner-style: unverified). No empty state for month/week/agenda found in source.

## 9. Shortcuts (`gcal-window.blp:11-130`, `src/gui/shortcuts-dialog.blp`)
Ctrl+N new event; Ctrl+F search; F9 sidebar; F8 / Ctrl+Alt+M manage calendars; F5 / Ctrl+R sync; Ctrl+T / Alt+Down / Home today; Alt+Left / PgUp previous; Alt+Right / PgDn next; Ctrl+PgUp/PgDn change view; Alt+1/2/3 views; Ctrl+plus/minus zoom; Ctrl+W close; Ctrl+Q quit; F10 menu; F1 help; Ctrl+? shortcuts. Mouse back/forward (buttons 8/9) navigate dates (`:133-141`).

## 10. Notable deviations from the HIG
- View switcher sits in a bottom ActionBar (wide policy) rather than the header bar (`gcal-window.blp:314-320`); HIG header-bar/view-switcher pages (reference/hig) generally place switchers in the header or bottom bar only on narrow: unverified exact page.
- Main menu has no Preferences entry and "Weather" submenu holding a custom widget (`:401-406`).
- Event editor is a 700x1000 dialog (taller than typical 600-800 dialogs); `height-request: 600` raises the window min height above the 360x294 mobile target.
