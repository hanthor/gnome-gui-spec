# AdwSpinnerPaintable

**A paintable spinner (libadwaita 1.6+) for places that take a `GdkPaintable`, such as `AdwStatusPage:paintable`.** For a plain spinner use the [`AdwSpinner`](spinner.md) widget. 1.10 adds icon-weight support.

```xml
<object class="AdwStatusPage">
  <property name="title" translatable="yes">Loading…</property>
  <property name="paintable">
    <object class="AdwSpinnerPaintable"/>
  </property>
</object>
```

**Real usage**: `sources/manuals/src/manuals-window.ui:81-83` — loading state in Manuals.
