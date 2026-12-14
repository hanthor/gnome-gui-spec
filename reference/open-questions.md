# Open questions: resolved and still unknown

Checked 2026-12-14 against upstream sources (clones at the commits cited). "Resolved" entries changed the spec.

| # | Question | Status | Answer and source | Spec change |
|---|----------|--------|-------------------|-------------|
| 1 | GTK deprecation versions (4.10 / 4.18) from memory | **Resolved** | `GDK_DEPRECATED_IN_4_10` on `GtkDialog`, `GtkMessageDialog`, `GtkFileChooser*`, `GtkColorChooser*`, `GtkFontChooser*`, `GtkAssistant`; `GDK_DEPRECATED_IN_4_18` on `GtkShortcutsWindow` (gtk @ bc1e3d6, `gtk/deprecated/*.h`). `GtkAboutDialog` has **no** deprecation macro. `gtk_event_controller_key_forward()` is deprecated in **4.24**, not 4.23 | [versions.md](versions.md), [deprecated.md](../components/deprecated.md) |
| 2 | GTK version of GNOME 51 | **Resolved (error found)** | GNOME 51 ships **GTK 4.24.2** and libadwaita 1.10.0 (gnome-build-meta `gnome-51`, `elements/sdk/gtk.bst`, `libadwaita.bst`); 4.23.x was the dev series. libadwaita 1.10.0 requires GTK >= 4.23.1 (`meson.build:37` at tag 1.10.0). `GtkEnumList` is Since 4.24 (`gtk/gtkenumlist.c:32`) | baseline now "GTK 4.24" everywhere |
| 3 | Ubuntu 26.04 libadwaita version | **Resolved** | 26.04 "resolute": libadwaita-1 **1.9.0** (release), **1.9.1** (updates), GTK 4.22.2/4.22.4 (Launchpad published sources API, 2026-12-14). 24.04 noble = 1.5.0 | [versions.md](versions.md) |
| 4 | GTK/GLib-to-portal mappings in skills/portals-sandbox | **Resolved** | all nine mappings located in source (table in the skill with file:line); Inhibit goes through the portal only when `gdk_display_should_use_portal` | [portals-sandbox](../skills/portals-sandbox/SKILL.md) |
| 5 | Does `AdwCssClassBinding` have Blueprint syntax? | **Resolved: no** | no construct in blueprint-compiler @ ddf3710; no `.ui`/`.blp` in libadwaita uses it; properties are construct-only (`adw-css-class-binding.c:459-511`). Declaring it as a builder object is untested: **unverified** | [css-class-binding.md](../components/css-class-binding.md) |
| 6 | Four icon names removed from icons.md | **Resolved (partly reverted)** | none of the four is in adwaita-icon-theme @ 2066120. But `info-outline-symbolic` is **built into GTK** (`gtk/gtk/icons/info-outline-symbolic.svg`) and used by Files, Settings, Calendar, Loupe: valid. `info-symbolic` ships only inside gnome-software, `input-pointing-stick-symbolic` only inside gnome-control-center, `sidebar-hide-symbolic` only in gtk-demo: stay out | [icons.md](icons.md), `scripts/check-icons.sh` whitelists `info-outline-symbolic`; stale `info-symbolic` uses in spec fixed |
| 7 | Is tokens/style-classes.md too strict about `title`/`subtitle`? | **Resolved: yes** | libadwaita sets and styles them inside rows, headerbar/windowtitle, shortcuts dialog (`_lists.scss:149,449-466`, `_header-bar.scss:215-221`); gnome-software reuses them in custom rows (`gs-app-row.ui:29-116`). Not valid free-standing | [style-classes.md](../tokens/style-classes.md) |
| 8 | Audit citation drift (System Monitor, Music) | **Resolved** | System Monitor: 72 drifted -> 0 (236 ok). Music: 12 stale -> 0; ported to `.blp`, `HeaderBar.ui` = `MainHeaderBar.blp`, `DiscListItem.ui` removed upstream. Other audits unchecked this pass | [system-monitor-scan](../audits/system-monitor-scan.md), [music-scan](../audits/music-scan.md) |
| 9 | `.dim-label` lint level | **Resolved** | warning unless the floor is libadwaita >= 1.7 (meson.build version, Cargo `v1_N` feature, or Flatpak `runtime-version`; GNOME 48 = 1.7 per gnome-build-meta) | `scripts/lint-app.sh`, fixtures `tests/fixtures/dimlabel-*` |

## Still unknown

- Whether a builder-XML `<object class="AdwCssClassBinding">` works (row 5).
- Audits other than the two re-pointed ones were not re-verified in this pass (`scripts/verify-citations.py audits/<x> <clone>` does it).
