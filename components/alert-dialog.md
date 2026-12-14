# AdwAlertDialog (libadwaita 1.5+; replaces AdwMessageDialog and GtkMessageDialog)

For short questions and confirmations. 2-3 responses is typical; the dialog
resizes to a "wide" layout when `prefer-wide-layout` is true.

```blueprint
Adw.AlertDialog dialog {
  heading: _("Delete Project?");
  body: _("“%s” and its history will be permanently deleted.");
  default-response: "cancel";
  close-response: "cancel";
  responses [
    cancel: _("_Cancel"),
    delete: _("_Delete") destructive,
  ]
}
```

```python
def confirm(self, name):
    d = Adw.AlertDialog(heading=_("Delete Project?"),
                        body=_("“%s” will be permanently deleted.") % name)
    d.add_response("cancel", _("_Cancel"))
    d.add_response("delete", _("_Delete"))
    d.set_response_appearance("delete", Adw.ResponseAppearance.DESTRUCTIVE)
    d.set_default_response("cancel"); d.set_close_response("cancel")
    d.choose(self, None, self._on_choose)           # async; or connect("response", ...)

def _on_choose(self, dialog, result):
    if dialog.choose_finish(result) == "delete": ...
```

| Property | Meaning |
|----------|---------|
| `heading` / `body` (+ `-use-markup`) | Title and explanation; heading is a short sentence, body gives consequences |
| `extra-child` | Widget between body and buttons (e.g. an entry for rename, a checkbox) |
| `default-response` | Enter activates it; for destructive confirmations make it the **safe** one |
| `close-response` | Result for Esc / window close |
| `prefer-wide-layout` | Use the wide layout when width allows |

Appearances: `default`, `suggested`, `destructive` (`Adw.ResponseAppearance`).
Use mnemonics (`_Cancel`). Prefer an undo toast over a dialog for reversible
deletions ([skills/delete-with-undo](../skills/delete-with-undo/SKILL.md)).
