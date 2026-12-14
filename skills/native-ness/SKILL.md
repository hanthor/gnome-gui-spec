---
name: gnome-native-ness
description: What makes an app feel native on GNOME rather than like a ported GTK/Qt/Electron app, and how to fix it. Covers theming (Adwaita, dark mode, accent color), icons, header bar and window conventions, settings storage (GSettings), single-instance/D-Bus activation, notifications instead of tray icons, keyboard model, and packaging metadata. Use when porting an app to GNOME, reviewing why an app "feels foreign", or before a Flathub submission.
---

# Skill: GNOME Native-ness

"Native" on GNOME means the app uses the platform's own mechanisms instead of
emulating another platform's. Each row: a tell that an app is a port, and the fix.
Run `scripts/lint-app.sh` first; it flags the machine-checkable rows (marked ★).

## 1. Theming: follow the platform, do not bring your own

| Tell | Fix |
|------|-----|
| Custom theme, fixed colors, own dark-mode toggle ★ | Use `AdwApplication`; it initializes libadwaita and follows the system via the Settings portal (`org.freedesktop.appearance` `color-scheme`, `accent-color`, `contrast`). No per-app toggle unless the app is a long-session editor (HIG ui-styling: then offer light / dark / follow system via `AdwStyleManager.color-scheme`). |
| `gtk-application-prefer-dark-theme`, `GTK_THEME` in code ★ | Delete; use `AdwStyleManager` |
| Hex colors in CSS ★ | `var(--accent-bg-color)` and friends: [tokens/colors.md](../../tokens/colors.md). Honors accent, dark, high contrast |
| Fonts/sizes hard-coded | Use typography classes; Adwaita Sans/Mono are the defaults; use `sp` units in breakpoints |
| Separate `style-dark.css` / `style-hc.css` | Deprecated (1.9). One `style.css` + media queries |

## 2. Windows and chrome

| Tell | Fix |
|------|-----|
| Menu bar, status bar, toolbars under the title | Client-side `AdwHeaderBar` in `AdwToolbarView`; one **primary menu** (`open-menu-symbolic`) holding Preferences, Keyboard Shortcuts, About ([skills/header-bar](../header-bar/SKILL.md)) |
| Hand-drawn title bar / own window buttons | Never; `AdwHeaderBar` follows the user's `decoration-layout` |
| Minimum width > 360 | Breakpoints, `width-request: 360` ([skills/adaptive-layout](../adaptive-layout/SKILL.md)) |
| Separate windows for Preferences/About | `AdwPreferencesDialog` / `AdwAboutDialog` ([components/dialog.md](../../components/dialog.md)) |
| Close button minimizes to tray | GNOME has no system tray. Close quits; background work is announced through a notification and the Background portal ([portals-sandbox](../portals-sandbox/SKILL.md)). `Gtk.StatusIcon`/AppIndicator code is a tell ★ |
| Confirmation dialogs for everything | Undo toast ([skills/delete-with-undo](../delete-with-undo/SKILL.md)) |

## 3. Keyboard model

Primary accelerator is Ctrl (not Alt, not Meta). Standard set (Ctrl+Q quit, Ctrl+W close,
Ctrl+, preferences, Ctrl+? shortcuts, F10 primary menu, F9 sidebar, Ctrl+F find, Esc closes
modal): [skills/shortcuts-window](../shortcuts-window/SKILL.md) and `reference/hig/keyboard-shortcuts.md`.
Declare accelerators on `GAction`s (`app.` / `win.`), not in key-press handlers, so they show up in the
shortcuts dialog and menus. Every action reachable by keyboard; visible focus; mnemonics (`_Save`) on labels.

## 4. Settings and state

| Tell | Fix |
|------|-----|
| `~/.config/myapp/config.ini`, JSON settings file ★ | GSettings schema; bind with `Gio.Settings.bind()`; restore window size/maximized from it ([skills/gsettings-backend](../gsettings-backend/SKILL.md)). Works in Flatpak via the app's own dconf path. |
| Preferences needing "Apply"/"OK" | Apply instantly; `AdwPreferencesDialog` has no OK button |
| Data in `~/.myapp` | XDG dirs (`GLib.get_user_data_dir()` etc.); in a sandbox these are per-app automatically |

## 5. Icons and identity

- App ID in reverse-DNS (`org.example.MyApp`) used **identically** for: `GApplication` id, `.desktop` filename, metainfo `<id>`, icon name, D-Bus name, GSettings schema id.
- App icon per HIG app-icons (simple, 3D-ish, with a symbolic variant) installed as `hicolor/scalable/apps/<app-id>.svg` and `hicolor/symbolic/apps/<app-id>-symbolic.svg`; UI icons are `-symbolic` Adwaita names validated with `scripts/check-icons.sh`.
- `.desktop` + AppStream `.metainfo.xml` (summary, description, screenshots, `<releases>`, `content_rating`, `<developer>`), required by Flathub and used by GNOME Software and the About dialog (`AdwAboutDialog.new_from_appdata()`).
- Names: HIG app-naming (short, no "GNOME" prefix unless official, no "for GNOME").

## 6. Process model

`AdwApplication` gives single-instance behavior and D-Bus activation for free: a second launch
activates the existing process (`activate` / `open` signals). Add `DBusActivatable=true` to the
`.desktop` file only if the app also installs a matching D-Bus service file. Do not write
your own lock files or "already running" dialogs.

## 7. Feedback and notifications

Toasts (`AdwToast`) for in-app events; system notifications (`Gio.Notification`) only
when the user is likely not looking at the window, max 3 buttons, header-case title (HIG notifications).
Never rely on notifications alone to convey state.

## Checklist

1. `lint-app.sh` clean 2. Dark + high contrast + 360 px width screenshot test
3. App works with `--user` Flatpak sandbox and no `--filesystem=host`
4. Only one `AdwApplication`, ids consistent 5. Run `skills/hig-audit` for the rest.
