# AdwAvatar (libadwaita 1.0+)

Circular user/contact image with initials fallback.

```blueprint
Adw.Avatar { size: 48; text: "Alice Example"; show-initials: true; }
```

| Property | Notes |
|----------|-------|
| `text` | Source of initials and the generated background color |
| `show-initials` | `false` shows `icon-name` (default `avatar-default-symbolic`) |
| `custom-image` | A `GdkPaintable`; overrides initials |
| `size` | Pixels |

Sets accessible role/label (1.7+). Pair with `AdwActionRow` `[prefix]` for people lists.
