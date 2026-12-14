# Platform Baseline & API Availability

> Verified 2026-12-14 against upstream: `gitlab.gnome.org/GNOME/libadwaita`
> (NEWS, `src/adw-*.h` availability macros, `doc/`), release.gnome.org, and
> Flathub. This file is upstream-derived; refresh it when it is older than one
> GNOME cycle (6 months).

## Current baseline

| Layer | Stable | Notes |
|-------|--------|-------|
| GNOME | **51 "A Coruña"** (2026-09-16) | previous: 50 "Tokyo" (2026-03-18) |
| libadwaita | **1.10.0** (ships with GNOME 51, needs GTK 4.23.1) | 1.9 = GNOME 50; `main` is 1.11.alpha |
| GTK | **4.23** (GNOME 51), 4.22 (GNOME 50) | GTK 4.22 added native SVG (`GtkSvg`) for icons |
| Flathub runtime | `org.gnome.Platform//51` and `//50` both published | use the newest unless you need a dependency pinned. Runtime 51 is built on freedesktop SDK **26.08**; 49/50 on **25.08** (read from the runtimes' metadata): match SDK extensions such as `rust-stable//26.08` |
| CI container | `ghcr.io/flathub-infra/flatpak-github-actions:gnome-51` exists | tags `gnome-44`..`gnome-51` listed in GHCR |
| blueprint-compiler | 0.22.2 | see [blueprint.md](blueprint.md) |
| HIG | unversioned | "HIG v47" in older docs = the 2024 snapshot; 7 pages re-mirrored 2026-12-14 |

What to target: **libadwaita 1.8 is the practical floor for new apps that want
`AdwShortcutsDialog`; 1.5 is the floor for the `AdwDialog` family.** Distros lag
(e.g. an LTS may ship libadwaita 1.5); Flatpak sidesteps this.

## Widgets by the version that introduced them

Verified from `ADW_AVAILABLE_IN_1_x` on each type in `src/adw-*.h`.

| Since | New widgets |
|-------|-------------|
| 1.2 | `AdwEntryRow`, `AdwPasswordEntryRow` |
| 1.3 | `AdwBanner`, `AdwTabButton`, `AdwTabOverview` |
| 1.4 | `AdwBreakpoint`, `AdwBreakpointBin`, `AdwNavigationView`/`NavigationPage`, `AdwNavigationSplitView`, `AdwOverlaySplitView`, `AdwSpinRow`, `AdwSwitchRow`, `AdwToolbarView` |
| 1.5 | `AdwDialog`, `AdwAlertDialog`, `AdwAboutDialog`, `AdwPreferencesDialog` |
| 1.6 | `AdwBottomSheet`, `AdwButtonRow`, `AdwMultiLayoutView`/`Layout`/`LayoutSlot`, `AdwSpinner`, `AdwSpinnerPaintable` |
| 1.7 | `AdwToggleGroup`/`AdwToggle`, `AdwInlineViewSwitcher`, `AdwWrapBox`/`AdwWrapLayout`; adaptive preview in GTK Inspector |
| 1.8 | `AdwShortcutsDialog`/`ShortcutsSection`/`ShortcutsItem`, `AdwShortcutLabel` |
| 1.9 | `AdwSidebar`/`SidebarSection`/`SidebarItem`, `AdwViewSwitcherSidebar` |
| 1.10 | `AdwCssClassBinding` (`adw_bind_property_to_css_class()`); `:prefix`/`:suffix` on sidebars |

## Deprecated (do not use in new code)

| Deprecated | Since | Use instead |
|-----------|-------|-------------|
| `AdwFlap` | 1.4 | `AdwOverlaySplitView` |
| `AdwLeaflet` | 1.4 | `AdwNavigationView` / `AdwNavigationSplitView` + `AdwBreakpoint` |
| `AdwSqueezer` | 1.4 | `AdwBreakpoint` / `AdwMultiLayoutView` |
| `AdwViewSwitcherTitle` | 1.4 | `AdwViewSwitcher` in the header bar + `AdwViewSwitcherBar` via breakpoint |
| `AdwMessageDialog` | 1.6 | `AdwAlertDialog` |
| `AdwAboutWindow` | 1.6 | `AdwAboutDialog` |
| `AdwPreferencesWindow` | 1.6 | `AdwPreferencesDialog` |
| `AdwEnumListModel` / `AdwEnumListItem` | 1.10 | `GtkEnumList` (GTK 4.23) |
| `style-dark.css`, `style-hc.css`, `style-hc-dark.css` autoload | 1.9 | `style.css` with `@media (prefers-color-scheme: dark)` / `prefers-contrast` |
| `.dim-label` | 1.7 | `.dimmed` (or `--dim-opacity`) |
| `.opaque` button | 1.6 | `.suggested-action` with overridden `--accent-*` variables |
| `.large-title` | 1.2 | `.title-1` |
| `.content` (list) | - | `.boxed-list` |
| `.sidebar` | - | `.navigation-sidebar` + `GtkSeparator` |
| `.app-notification` | - | `AdwToast` |
| `.flat` on header bar | 1.4 | `AdwToolbarView` |

GTK-side deprecations that matter for GNOME apps (GTK 4.10-4.18, from GTK docs, not re-verified here): `GtkDialog`, `GtkMessageDialog`, `GtkAboutDialog`, `GtkFileChooserDialog`/`GtkFileChooserNative` (use `GtkFileDialog`), `GtkColorChooserDialog` (use `GtkColorDialog`), `GtkFontChooserDialog` (use `GtkFontDialog`), `GtkShortcutsWindow` (use `AdwShortcutsDialog`), `GtkAssistant`.
GTK 4.23: `gtk_event_controller_key_forward()` is deprecated.

## Behavioural changes worth knowing

- 1.6: `AdwApplicationWindow`/`AdwWindow` default minimum size is 360x200; `.destructive-action` restyled to differ clearly from `.suggested-action`; system accent color supported on Linux (Settings > Appearance).
- 1.6: every named color has a CSS variable (`@accent_bg_color` -> `var(--accent-bg-color)`); see [tokens/colors.md](../tokens/colors.md).
- 1.7: border radii increased, grays tinted colder; `:visible-page-tag` on `AdwNavigationView`; `AdwPreferencesPage:banner`; `AdwToastOverlay.dismiss_all()`.
- 1.7: `--document-font-*`/`--monospace-font-*` variables. 1.8: `.document` style class; `AdwApplication` auto-wires `app.shortcuts` if `shortcuts-dialog.ui` resource is present.
- 1.9: reduced-motion media query honoured by the stylesheet and most widgets (crossfades instead of slides); `GTK_DEBUG=builder` prints deprecations for all standard widgets.
- 1.10: Android build + settings backend; `AdwOverlaySplitView` overlay sidebar gets a unique style class.
- Adwaita Sans (Inter-based) / Adwaita Mono replaced Cantarell/Source Code Pro as system fonts (HIG typography page, 2025).

## Known upstream staleness

- The HIG *Windows* page (developer.gnome.org/hig) still lists `AdwAboutWindow` and `AdwPreferencesWindow` under API Reference although both are deprecated since libadwaita 1.6 (hig-www has no commit touching it since 2024-09). Follow this file, not that list.
- The HIG itself carries no version number. Its last content changes before this refresh: keyboard shortcuts page for the shortcuts dialog (2025-08), Adwaita Sans replacing Cantarell (2025-02/03), `AdwViewSwitcherTitle` removal (2024-09), header-bar `AdwButtonContent` (2026-06), typo fix in keyboard (2026-06).

## Sources

- libadwaita `NEWS`, `src/adw-*.h` (`ADW_AVAILABLE_IN_*`, `ADW_DEPRECATED_IN_*`), `doc/style-classes.md`, `doc/css-variables.md`
- libadwaita `doc/migrating-to-breakpoints.md`, `doc/migrating-to-adaptive-dialogs.md` (upstream migration guides)
- https://release.gnome.org/51/developers/ and /50/developers/
- Flathub appstream API for `org.gnome.Platform`
