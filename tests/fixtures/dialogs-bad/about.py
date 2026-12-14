# Deliberately wrong (lint fixture, never executed)
from gi.repository import Adw


class ExampleOutput(Adw.Window):
    def __init__(self, parent):
        super().__init__()
        self.set_transient_for(parent)
        self.set_modal(True)
