---
name: gnome-look-and-feel
description: "Make a new GNOME app indistinguishable in style from the core apps (Settings, Files, Text Editor, Calendar, Console, Loupe, Software, Contacts, Clocks, Calculator): measured window sizes, breakpoints, spacing, type classes, icons, menus, dialogs, empty states, with a final checklist. Use when building or restyling an app and asked to match GNOME's own apps, when a UI \"looks off\" next to Files or Settings, or before polishing a release."
---

# Skill: Look and Feel of the GNOME Core Apps

Numbers and evidence: [reference/core-app-conventions.md](../../reference/core-app-conventions.md) (house style, HIG-vs-practice table) and one
cited page per app in [reference/core-apps/](../../reference/core-apps/). This skill is the procedure; do not copy numbers from here.

## Procedure

1. **Pick the closest core app as your model** and read only its page:

| Your app is like | Model | Page |
|------------------|-------|------|
| Many settings grouped by topic | Settings | `core-apps/settings.md` |
| Browser of items with a sidebar + toolbar | Files | `core-apps/files.md` |
| Document editor, tabs | Text Editor / Console | `core-apps/text-editor.md`, `console.md` |
| Viewer with an info panel | Loupe | `core-apps/loupe.md` |
| Catalogue with 3-4 top-level views | Software, Clocks | `core-apps/software.md`, `clocks.md` |
| List + detail (people, messages) | Contacts | `core-apps/contacts.md` |
| Time-based views, popovers | Calendar | `core-apps/calendar.md` |
| Single-purpose tool with modes | Calculator | `core-apps/calculator.md` |

2. **Window**: `width-request: 360`, `height-request: 294` unless you truly need more; one breakpoint at 550-600sp that collapses the sidebar or reveals the bottom `AdwViewSwitcherBar`; default size content-driven (see conventions table). Structure `AdwApplicationWindow > AdwToolbarView > AdwHeaderBar`.
3. **Header bar**: icon buttons with tooltips; primary menu last (`open-menu-symbolic`, tooltip "Main Menu") with one trailing group `Preferences`, `Keyboard Shortcuts`, `Help`, `About <App>`. Search = toggle + `GtkSearchBar`. No label-only buttons in the main header.
4. **Layout**: margins 12, inner spacing 6, outer/grid 18, section gaps 24; prefer stock containers (`AdwPreferencesPage/Group`, `boxed-list`, `AdwClamp`) over custom padding. Leave split-view widths at libadwaita defaults unless content demands otherwise.
5. **Type and colour**: stock classes only (`title-1..4`, `heading`, `caption`, `dimmed`, `numeric`, `monospace`); `dimmed` not `dim-label` (libadwaita 1.7+). Colours via CSS variables ([tokens/colors.md](../../tokens/colors.md)); no hard-coded hex.
6. **Preferences**: `AdwPreferencesDialog`, one page, 3-8 groups, bare-noun group titles, descriptions only where needed ([skills/preferences-dialog](../preferences-dialog/SKILL.md)).
7. **Dialogs**: `AdwAlertDialog` with a question heading ("Close Window?"), cancel as default and close response, `destructive` on the committing response ([components/alert-dialog.md](../../components/alert-dialog.md)); prefer an undo toast when the action is reversible ([skills/delete-with-undo](../delete-with-undo/SKILL.md)).
8. **Empty/loading**: `AdwStatusPage` with symbolic icon, Title Case title, one short sentence, optional `pill suggested-action` button ([skills/empty-state](../empty-state/SKILL.md)); `AdwSpinner` for loading.
9. **Icons**: stock symbolic names, verified with `scripts/check-icons.sh`; app-specific glyphs bundled in your resources.
10. **Shortcuts**: `AdwShortcutsDialog` plus HIG baseline ([skills/shortcuts-window](../shortcuts-window/SKILL.md)).

## Checklist (run before calling it done)

- [ ] `scripts/lint-app.sh <dir>` clean (warnings read, not ignored)
- [ ] 360 wide window is usable; no horizontal scrollbars; breakpoint tested in the GTK Inspector adaptive preview
- [ ] Primary menu has `About`, and `Help` if the app has docs; no Quit/Close items
- [ ] Every icon-only button has a tooltip; header-bar controls fit at 360
- [ ] Spacing values are from 6/12/18/24; any other value has a reason
- [ ] No pixel font sizes (except display text); only style classes
- [ ] Header Case for buttons, titles, menu items (verbs such as "Is" capitalized); sentence case for descriptions
- [ ] Alert headings are questions; destructive response styled; one suggested or destructive button per view
- [ ] Empty, loading, error states exist for every list/page
- [ ] Looks right in light, dark, and high contrast; accent colour follows the system

Where core apps themselves deviate from the HIG, follow the HIG: see the "HIG vs practice" table in the conventions page.
