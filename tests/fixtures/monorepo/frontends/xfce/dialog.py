import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk

# GTK 3 frontend in the same monorepo: Gtk.Dialog, must not be scanned
d = Gtk.Dialog(title="x")
d.set_title(_("Wait..."))
