import subprocess
from gi.repository import Gtk, Adw

# Deliberately wrong (lint fixture, never executed)
dialog = Gtk.FileChooserDialog(title="Open")
prefs = Adw.PreferencesWindow()
Gtk.Settings.get_default().set_property("gtk-application-prefer-dark-theme", True)
subprocess.run(["xdg-open", "https://example.org"])
tray = Gtk.StatusIcon()
button.set_tooltip_text("Save...")
