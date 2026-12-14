# Design Tokens: Colors, Accents, CSS Variables

> Source: libadwaita `doc/css-variables.md` and `doc/style-classes.md` (1.10,
> verified 2026-12-14). Since 1.6 every named color is also a CSS variable.

## Rule of thumb

Never hard-code hex. Use a variable so light/dark/high-contrast and the user's
accent color all work. `lint-app.sh` flags hex/rgb() literals.

```css
.my-widget { background: var(--card-bg-color); color: var(--card-fg-color); }
.my-accent-text { color: var(--accent-color); }   /* "standalone" accent: readable on window bg */
```

## Accent colors (system setting, libadwaita 1.6+, Linux/Windows)

The user picks one of nine; apps inherit it automatically through
`--accent-bg-color` / `--accent-fg-color` / `--accent-color`. Do not override
app-wide unless the app is intentionally branded.

| Accent | `--accent-*` variable | Light bg hex |
|--------|----------------------|--------------|
| Blue (default) | `--accent-blue` | `#3584e4` |
| Teal | `--accent-teal` | `#2190a4` |
| Green | `--accent-green` | `#3a944a` |
| Yellow | `--accent-yellow` | `#c88800` |
| Orange | `--accent-orange` | `#ed5b00` |
| Red | `--accent-red` | `#e62d42` |
| Pink | `--accent-pink` | `#d56199` |
| Purple | `--accent-purple` | `#9141ac` |
| Slate | `--accent-slate` | `#6f8396` |

Per-widget override must also set the standalone color:

```css
my-widget {
  --accent-bg-color: var(--purple-3);
  --accent-color: oklab(from var(--accent-bg-color) var(--standalone-color-oklab));
}
```

`--standalone-color-oklab` is `min(l, 0.5) a b` (light) / `max(l, 0.85) a b` (dark).
Custom "destructive-looking" suggested button (replaces deprecated `.opaque`):

```css
.my-danger { --accent-bg-color: var(--destructive-bg-color);
             --accent-fg-color: var(--destructive-fg-color);
             --accent-color: var(--destructive-color); }
```

## Named color variables (each has `-bg-color` / `-fg-color`; some a standalone `-color`)

| Group | Variables |
|-------|-----------|
| Accent | `--accent-bg-color` `--accent-fg-color` `--accent-color` |
| Status | `--destructive-*`, `--success-*`, `--warning-*`, `--error-*` (each `-bg-color`, `-fg-color`, `-color`) |
| Window / view | `--window-bg-color` `--window-fg-color` `--view-bg-color` `--view-fg-color` |
| Header bar | `--headerbar-bg-color` `--headerbar-fg-color` `--headerbar-border-color` `--headerbar-backdrop-color` `--headerbar-shade-color` `--headerbar-darker-shade-color` |
| Cards / dialogs / popovers | `--card-bg-color` `--card-fg-color` `--card-shade-color`, `--dialog-bg-color` `--dialog-fg-color`, `--popover-bg-color` `--popover-fg-color` `--popover-shade-color` |
| Sidebars | `--sidebar-bg-color` `--sidebar-fg-color` `--sidebar-backdrop-color` `--sidebar-border-color` `--sidebar-shade-color`; `--secondary-sidebar-*` (same set) |
| Misc | `--thumbnail-bg-color` `--thumbnail-fg-color` `--overview-bg-color` `--overview-fg-color` `--active-toggle-bg-color` `--active-toggle-fg-color` `--scrollbar-outline-color` `--shade-color` |
| Opacity / radius | `--border-opacity` `--dim-opacity` `--disabled-opacity` `--border-color` `--window-radius` (15px, 0 when maximized/fullscreen) |
| Fonts (1.7+) | `--document-font-family` `--document-font-size` `--monospace-font-family` `--monospace-font-size` |
| Palette | `--blue-1`..`--blue-5`, same for `green yellow orange red purple brown`, `--light-1..5`, `--dark-1..5` |

Legacy `@accent_bg_color`-style names still work (each variable defaults to its
named color), so older CSS keeps working.

## High contrast / reduced motion

Do not write separate high-contrast files: `style-hc.css`, `style-dark.css`
and `style-hc-dark.css` autoloading is **deprecated (1.9)**. Use one `style.css`:

```css
@media (prefers-color-scheme: dark) { .brand { color: var(--blue-2); } }
@media (prefers-contrast: more)     { .brand { border: 1px solid var(--border-color); } }
```
