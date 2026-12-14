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
`notify::` handler with `add_css_class()`/`remove_css_class()`. Not yet exposed in
Blueprint syntax (unverified; use code).
