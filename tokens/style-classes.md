# Design Tokens: CSS Style Classes

> Source: libadwaita `doc/style-classes.md` (1.10, verified 2026-12-14). Classes
> marked *not in libadwaita* are GTK-internal or app conventions; check before use.

## Buttons

| Class | Effect |
|-------|--------|
| `suggested-action` | Accent-colored primary action (Save, Install, New). One per view. |
| `destructive-action` | Red; Delete, Clear History (1.6+: clearly distinct from suggested) |
| `flat` | No background until hover; header bar and toolbar buttons |
| `raised` | Forces a normal button look inside toolbars |
| `circular` | Round icon button |
| `pill` | Wide, rounded standalone CTA |
| `card` | Card surface (also usable on rows/boxes) |
| `opaque` | **Deprecated 1.6**; override `--accent-*` on `.suggested-action` instead |

## Toggle groups (`AdwToggleGroup`, 1.7+)

`flat` (button-like, no background), `round` (rounded group and toggles); combinable.

## Grouping and lists

| Class | Use |
|-------|-----|
| `linked` | On a `GtkBox` with no spacing: children render as one control |
| `toolbar` | On a horizontal `GtkBox`: toolbar look, buttons turn flat (header bars/action bars/search bars get it automatically) |
| `boxed-list` | `GtkListBox` as a rounded card list (replaces deprecated `.content`) |
| `boxed-list-separate` | Boxed list whose rows are separate cards (1.6+) |
| `navigation-sidebar` | Sidebar list rows (also `GtkGridView`/`GtkFlowBox` since 1.6); replaces deprecated `.sidebar` |
| `property` | `AdwActionRow` as title-below-value property row (1.4+) |
| `card` (+ `activatable` for hover/active states), `frame` (1px border), `view` (view colors), `background` (window colors) | Surfaces |
| `compact` | On `AdwStatusPage`: smaller layout |
| `inline` | Borderless `GtkTextView` (1.6+) |
| `spacer` | On a `GtkSeparator`: invisible gap between toolbar groups |
| `selection-mode` | Check buttons styled for selection mode |
| `undershoot-{top,bottom,start,end}` | Scroll undershoot indicator on scrolled windows |
| `osd` | On-screen overlay style (floating toolbars, overlay buttons) |

## Typography

| Class | Notes |
|-------|-------|
| `title-1` .. `title-4` | Four title levels; `title-1` only with lots of whitespace (greeters, tours) |
| `heading` | Standard UI heading |
| `caption-heading`, `caption` | Smaller text; column headers / metadata |
| `body` | Increases line height for readable running text |
| `document` | Document font (1.8+); `--document-font-family/size` |
| `monospace` | Monospace font (also for property rows, 1.6+) |
| `numeric` | Tabular figures for clocks/aligned numbers |
| `dimmed` | **Since 1.7**: partial transparency (`--dim-opacity`); replaces `dim-label` |
| `large-title` | **Deprecated 1.2**: use `title-1` |
| `dim-label` | **Deprecated 1.7**: use `dimmed` |

*`title` / `subtitle` are structural, not free-standing.* They are not in libadwaita's public style-class
docs, but libadwaita sets them on its own inner labels (`src/adw-action-row.ui:53,73,92`,
`adw-entry-row.ui:44,60`, `adw-window-title.ui:17`) and styles them only inside a container: `headerbar .title/.subtitle`
(`src/stylesheet/widgets/_header-bar.scss:215-221`), `row > ... > .title/.subtitle` (`_lists.scss:149,449-466`),
`.shortcuts-dialog > .subtitle`. Core apps reuse them inside custom list rows (gnome-software
`src/gs-app-row.ui:29-116`), where the row scope applies. Rule: fine inside a `GtkListBoxRow`/headerbar-like
container that you want to match AdwActionRow's look; elsewhere use `heading`/`title-N`/`caption`/`dimmed`.
`large-button` is not in libadwaita docs: do not use it.
unusable; libadwaita @ 50e4639 shows that was too strict.)

## Colors

`accent`, `success`, `warning`, `error` (text-color classes using the standalone
colors; usable on labels and icons). See [colors.md](colors.md).

## Other

| Class | Use |
|-------|-----|
| `devel` | On a `GtkWindow`: striped header bar for nightly/unstable builds (apps set it when the profile is `development`) |
| `lowres-icon` (icons 32x32 or smaller), `icon-dropshadow` (larger) | App icon shadows (`AdwStatusPage`/about pages) |
| `menu` | On a `GtkPopover` containing a `GtkListBox`/`GtkListView`: menu look |

## Deprecated

`.content` -> `.boxed-list`; `.sidebar` -> `.navigation-sidebar` + `GtkSeparator`;
`.app-notification` -> `AdwToast`; `.large-title` -> `.title-1`; flat header bar
`.flat` -> `AdwToolbarView`; `.opaque` -> accent overrides; `.dim-label` -> `.dimmed`.
Full table with versions: [../reference/versions.md](../reference/versions.md).

## Compound patterns

| Combination | Where |
|-------------|-------|
| `suggested-action` `pill` | Primary standalone CTA |
| `circular` `flat` | Header bar icon-only secondary action |
| `caption` `dimmed` | Secondary metadata text |
| `flat` `round` (toggle group) | Compact mode switcher |

## App-specific CSS convention

Scope custom CSS with a namespace class on the window:

```xml
<style><class name="org-gnome-TextEditor"/></style>
```

```css
.org-gnome-TextEditor .preview { }
```

## Anti-patterns

- Hard-coding font sizes in CSS (`font-size: 0.9em`); use typography classes
- Custom class names that duplicate Adwaita (`medium-pill` instead of `.pill`)
- Inline style properties in Blueprint (use classes)
- Hard-coded colors (use `var(--...)`, see [colors.md](colors.md))
