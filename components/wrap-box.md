# AdwWrapBox (libadwaita 1.7+)

Like `GtkBox`, but children wrap onto new lines like words in a paragraph (unlike
`GtkFlowBox`, there is no grid). Good for tag/chip lists and toolbars that must not
overflow.

```blueprint
Adw.WrapBox {
  child-spacing: 6;      // between children on a line
  line-spacing: 6;       // between lines
  Gtk.Button { label: _("Python"); styles ["pill"] }
  Gtk.Button { label: _("Rust"); styles ["pill"] }
}
```

| Property | Notes |
|----------|-------|
| `orientation`, `pack-direction`, `wrap-reverse` | Fill direction |
| `align`, `justify`, `justify-last-line` | Line alignment / justification (1.8 fixed `spread`) |
| `wrap-policy` | `natural` (default) or `minimum` (shrink children before wrapping) |
| `natural-line-length` | Natural size; set it inside popovers |
| `line-homogeneous` | Equal line heights |
| `*-unit` | Scale spacing with text scale factor (`sp`) |

`AdwWrapLayout` is the layout manager behind it. It ignores CSS `border-spacing`.
