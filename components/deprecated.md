# Deprecated Widgets and Their Replacements

Still compile, still appear in older apps, must not appear in new code.
`scripts/lint-app.sh` flags every name in the first column. Versions verified from
`ADW_DEPRECATED_IN_*` in libadwaita headers; see [../reference/versions.md](../reference/versions.md).

| Deprecated | Since | Replace with | Migration notes |
|------------|-------|--------------|-----------------|
| `AdwFlap` | 1.4 | [`AdwOverlaySplitView`](overlay-split-view.md) | `flap` -> `sidebar`, `reveal-flap` -> `show-sidebar`, `flap-position` -> `sidebar-position`; fold with a breakpoint (`collapsed: true`) |
| `AdwLeaflet` | 1.4 | [`AdwNavigationView`](navigation-view.md) (stack) or [`AdwNavigationSplitView`](navigation-split-view.md) (sidebar/content) | Pages become `AdwNavigationPage` with tags; folding is a breakpoint, not a policy. Guide: libadwaita `doc/migrating-to-breakpoints.md` |
| `AdwSqueezer` | 1.4 | [`AdwBreakpoint`](breakpoint.md) setters (`visible`), or [`AdwMultiLayoutView`](multi-layout-view.md) | |
| `AdwViewSwitcherTitle` | 1.4 | `AdwViewSwitcher` as header bar `title-widget` + `AdwViewSwitcherBar` revealed by a breakpoint | HIG removed its reference to it (2024-09) |
| `AdwMessageDialog` | 1.6 | [`AdwAlertDialog`](alert-dialog.md) | `present(parent)` replaces `set_transient_for`; `choose()` is async-friendly |
| `AdwAboutWindow` | 1.6 | `AdwAboutDialog` ([skills/about-dialog](../skills/about-dialog/SKILL.md)) | `AdwAboutDialog.new_from_appdata()` builds it from metainfo |
| `AdwPreferencesWindow` | 1.6 | `AdwPreferencesDialog` ([skills/preferences-dialog](../skills/preferences-dialog/SKILL.md)) | |
| `AdwEnumListModel` | 1.10 | `GtkEnumList` (GTK 4.24) | |
| `GtkDialog`, `GtkMessageDialog` | GTK 4.10 | `AdwDialog` / `AdwAlertDialog` | |
| `GtkAboutDialog` | not marked (see versions.md) | `AdwAboutDialog` | No `GDK_DEPRECATED_IN` on it, but the HIG/libadwaita path is `AdwAboutDialog`; lint flags it as legacy |
| `GtkFileChooserDialog`, `GtkFileChooserNative` | GTK 4.10 | `GtkFileDialog` (uses the FileChooser portal) | |
| `GtkColorChooserDialog`, `GtkFontChooserDialog` | GTK 4.10 | `GtkColorDialog`, `GtkFontDialog` | |
| `GtkShortcutsWindow` | GTK 4.18 | [`AdwShortcutsDialog`](shortcuts-dialog.md) (libadwaita 1.8+) | |
| `GtkAssistant` | GTK 4.10 | `AdwCarousel` / `AdwNavigationView` ([skills/wizard-assistant](../skills/wizard-assistant/SKILL.md)) | |

GTK-side versions verified 2026-12 against `GDK_DEPRECATED_IN_4_x` macros in GTK main (@ bc1e3d6); see [versions.md](../reference/versions.md).
