# AdwSpinner (libadwaita 1.6+)

The loading indicator widget. 16x16 to 64x64, scales to available space; use
`halign`/`valign` with `width-request`/`height-request` to fix a size. Accessible
role is progress bar. Replaces `GtkSpinner` in libadwaita apps (GTK 4.23's own spinner
is now animated SVG, but `AdwSpinner` is the HIG-matching choice).

```blueprint
Adw.Spinner { halign: center; valign: center; width-request: 48; height-request: 48; }
```

Where a widget is impractical (e.g. `AdwStatusPage:paintable`), use
[spinner-paintable.md](spinner-paintable.md). 1.10: `AdwSpinnerPaintable` supports icon weight.
For loading *pages*, put the spinner in a `GtkStack` page, or use `AdwStatusPage` with the paintable
(see [skills/empty-state](../skills/empty-state/SKILL.md)). Respect reduced motion (GTK 4.23 handles it for stack/revealer/spinner).
