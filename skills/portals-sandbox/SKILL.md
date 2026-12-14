---
name: gnome-portals-sandbox
description: Make a GTK4/libadwaita app sandbox-correct under Flatpak by using XDG desktop portals (file chooser, open URI, notifications, background, settings, print, secrets, screenshots) instead of static permissions, and write the minimum finish-args. Use when adding file/URL/notification features, trimming Flatpak permissions, answering Flathub review comments on finish-args, or debugging "works natively, broken in Flatpak".
---

# Skill: Portals and the Flatpak Sandbox

Flathub policy: when a suitable portal exists and covers the use case, **using it is
mandatory instead of a static permission** (docs.flathub.org requirements). Portals also
work unsandboxed, so one code path serves both.

## Feature -> API that uses a portal for you

| You want to | Use | Portal |
|-------------|-----|--------|
| Pick/save files | `Gtk.FileDialog` (`open`, `save`, `select_folder`, `open_multiple`) | FileChooser |
| Open a URL / file in the default app | `Gtk.UriLauncher`, `Gtk.FileLauncher` | OpenURI |
| System notification | `Gio.Notification` via `Gio.Application.send_notification()` | Notification |
| Light/dark, accent color, contrast | `Adw.StyleManager` (libadwaita reads `org.freedesktop.appearance`) | Settings |
| Print | `Gtk.PrintOperation` | Print |
| Network / power / memory state | `Gio.NetworkMonitor`, `Gio.PowerProfileMonitor`, `Gio.MemoryMonitor` | NetworkMonitor, PowerProfileMonitor, MemoryMonitor |
| Keep screen on / prevent suspend | `Gtk.Application.inhibit()` | Inhibit |
| Passwords/tokens | libsecret (`Secret.password_store`) | Secret |
| Run in background / autostart | libportal `request_background()` | Background |
| Screenshot, screencast, camera, location, global shortcuts, wallpaper, email, trash, USB | libportal (`Xdp.Portal`) or direct D-Bus | Screenshot, ScreenCast, Camera, Location, GlobalShortcuts, Wallpaper, Email, Trash, Usb |

The portal list is from `xdg-desktop-portal/data/org.freedesktop.portal.*.xml` (checked 2026-12-14; also Account, Clipboard, Documents, DynamicLauncher, FileTransfer, GameMode, InputCapture, RemoteDesktop, Realtime, ProxyResolver).

The GTK/GLib/libadwaita-to-portal mappings were checked in source (GTK bc1e3d6, GLib 0850e3e, libadwaita 50e4639, libsecret main, libportal main, 2026-12-14); all hold:

| Call | Evidence |
|------|----------|
| `Gtk.FileDialog` -> FileChooser | wraps `GtkFileChooserNative` (`gtk/gtkfiledialog.c:876-917`), whose docs name the portal (`gtkfilechoosernative.c:178`) |
| `Gtk.UriLauncher` / `FileLauncher` -> OpenURI | `gtkurilauncher.c:351`, `gtkfilelauncher.c:596-606` (only when `gdk_display_should_use_portal`) |
| `Gio.Notification` -> Notification | GLib backend `portal`, active when `glib_should_use_portal()` (`gio/gportalnotificationbackend.c:46-52`) |
| `Adw.StyleManager` -> Settings | `src/adw-settings-impl-portal.c:159-179` reads `org.freedesktop.appearance` `color-scheme`, `contrast`, `accent-color` |
| `Gtk.PrintOperation` -> Print | `gtk/print/gtkprintoperation-portal.c:50` |
| `Gio.NetworkMonitor` / `PowerProfileMonitor` / `MemoryMonitor` | `gio/gnetworkmonitorportal.c`, `gpowerprofilemonitorportal.c`, `gmemorymonitorportal.c`; also `g_file_trash` via `gtrashportal.c` |
| `Gtk.Application.inhibit()` -> Inhibit | `gtk/gtkapplication-dbus.c:362` (portal only when `gdk_display_should_use_portal`; otherwise the session manager) |
| libsecret -> Secret | `secret-backend.c:156`: inside Flatpak/Snap it uses the file backend, which talks to the Secret portal |
| libportal `request_background()` -> Background | `libportal/background.c` (libportal main) |

Do not use: `Gtk.FileChooserDialog`/`FileChooserNative` (deprecated), `subprocess` with `xdg-open`, `notify-send`,
tray icons, reading `~/.config/gtk-4.0/` or `gsettings get org.gnome.desktop.interface` directly.

## Minimum finish-args

```json
"finish-args": [
  "--share=ipc",
  "--socket=wayland",
  "--socket=fallback-x11",
  "--device=dri"
]
```

Add only with a reason: `--share=network` (any network), `--socket=pulseaudio` (audio), `--device=all`
(cameras/USB: prefer portals), `--filesystem=xdg-download:ro` etc. (narrow, read-only). Avoid
`--filesystem=host|home`, `--talk-name=org.freedesktop.Flatpak`, `--socket=x11` without wayland,
`--env=GTK_THEME`. Do not request dconf access for GSettings: it works with the app's own path.

Lint before submitting:

```bash
flatpak run --command=flatpak-builder-lint org.flatpak.Builder manifest org.example.MyApp.json
flatpak run --command=flatpak-builder-lint org.flatpak.Builder repo repo
```

Flathub's linter reports `finish-args-*` rules (for example `finish-args-contains-both-x11-and-fallback`,
`finish-args-x11-without-ipc`, `finish-args-full-home-config-access`); fix each or justify it in the PR.

## Debugging

| Symptom | Check |
|---------|-------|
| File dialog shows only the sandbox | Using `GtkFileChooserDialog`? switch to `GtkFileDialog`; opened files arrive via the document portal as `/run/user/.../doc/...` paths, so keep the `GFile`, do not store raw paths: reopen later via the file's URI |
| Settings not persisting | Schema id must equal the app id path; schema installed and compiled in the manifest |
| Theme/dark mode ignored | Running without `AdwApplication`? Portal Settings reachable? `flatpak run --command=sh` then `gdbus introspect --session --dest org.freedesktop.portal.Desktop --object-path /org/freedesktop/portal/desktop` |
| Notifications silent | App id must match the `.desktop` file; send through `Gio.Application` not a raw D-Bus call |
| Need to see what the sandbox allows | `flatpak info --show-permissions org.example.MyApp`; `flatpak run --log-session-bus` / `--log-system-bus` |
| Override while testing | `flatpak override --user --filesystem=... org.example.MyApp` (never ship it) |

## Rust/Python specifics

- PyGObject: `Gtk.FileDialog().open(parent, None, cb)` then `open_finish(result)` in the callback; catch `GLib.Error` for cancellation (`Gtk.DialogError.DISMISSED`).
- gtk4-rs: `gtk::FileDialog::builder().build().open(Some(&win), gio::Cancellable::NONE, |res| ...)`; use `ashpd` for portals without a GTK wrapper.
- Both: keep the `Gio.File` objects, not path strings, for anything that outlives a session.

See also: [skills/flatpak-packaging](../flatpak-packaging/SKILL.md) (full manifest), [skills/gsettings-backend](../gsettings-backend/SKILL.md).
