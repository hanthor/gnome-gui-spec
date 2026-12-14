# Deliberately wrong (lint fixture, never executed): hex and rgba() in CSS strings in code
CSS = """
.qr { background-color: #ffffff; color: rgba(0, 0, 0, 0.8); }
.card { color: @accent_color; }
"""
