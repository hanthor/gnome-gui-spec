# AdwCssClassBinding (libadwaita 1.10+)

Declaratively toggle a CSS class on a widget from a GObject property, like
`GBinding` but target = a style class.

```c
adw_bind_property_to_css_class (source, "is-loading", widget, "loading", G_BINDING_DEFAULT);
/* custom mapping (any property type -> bool): */
adw_bind_property_to_css_class_full (source, "count", widget, "has-items", G_BINDING_DEFAULT,
                                     int_to_bool, NULL, NULL, NULL);
```

`G_BINDING_INVERT_BOOLEAN` inverts a bool. The binding lives until source or target is
finalized; GC languages may need to hold/unbind explicitly. Before 1.10, do it in a
`notify::` handler with `add_css_class()`/`remove_css_class()`. Blueprint/UI-file syntax: **none**. blueprint-compiler (main @ ddf3710) has no construct for it
and no libadwaita `.ui`/`.blp` instantiates it (libadwaita @ 50e4639). The type is a plain
`GObject` whose five properties (`source`, `source-property`, `target`, `target-css-class`,
`flags`) are all construct-only (`src/adw-css-class-binding.c:459-511`), so declaring it as a
builder object is conceivable but untested here (unverified); create it in code. Resolved in
[reference/open-questions.md](../reference/open-questions.md).
