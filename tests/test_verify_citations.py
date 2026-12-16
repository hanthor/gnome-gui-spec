#!/usr/bin/env python3
"""Tests for scripts/verify-citations.py.

The script takes an audit markdown file and a source checkout, so each test builds a
throwaway audit and checkout in a temp dir and runs the script as a subprocess.

Run: python3 -I -m unittest discover -s tests -p 'test_*.py'
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "scripts", "verify-citations.py")


def numbered(n, **marks):
    """n filler lines; marks maps a 1-based line number to its text."""
    return "\n".join(marks.get(str(i), f"filler {i}") for i in range(1, n + 1)) + "\n"


class VerifyCitations(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, self.tmp)
        self.repo = os.path.join(self.tmp, "repo")
        os.makedirs(self.repo)

    def src(self, rel, body):
        path = os.path.join(self.repo, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf8") as fh:
            fh.write(body)

    def run_script(self, *audit_lines, flags=()):
        audit = os.path.join(self.tmp, "a-scan.md")
        with open(audit, "w", encoding="utf8") as fh:
            fh.write("\n".join(audit_lines) + "\n")
        r = subprocess.run(
            [sys.executable, "-I", SCRIPT, audit, self.repo, *flags], capture_output=True, text=True
        )
        counts = {}
        if r.stdout:
            counts = {k: int(v) for k, v in re.findall(r"(\w+)=(\d+)", r.stdout.splitlines()[0])}
        return r, counts

    def test_wrong_argument_count_prints_usage_and_exits_nonzero(self):
        r = subprocess.run([sys.executable, "-I", SCRIPT], capture_output=True, text=True)
        self.assertEqual(r.returncode, 1)
        self.assertIn("Usage: scripts/verify-citations.py", r.stderr)

    def test_citation_in_range_without_a_class_is_ok(self):
        self.src("src/win.c", numbered(10))
        r, c = self.run_script("see `src/win.c:5`")
        self.assertEqual(r.returncode, 0)
        self.assertEqual(c, {"ok": 1, "drift": 0, "gone": 0, "missing": 0, "range": 0})
        self.assertIn("a-scan.md vs", r.stdout.splitlines()[0])
        self.assertIn("1 citations", r.stdout)

    def test_all_three_citation_syntaxes_are_recognised(self):
        self.src("src/win.c", numbered(10))
        r, c = self.run_script("`src/win.c:2`", "win.c | 3", "win.c line 4", "win.c lines 5-7")
        self.assertEqual(c["ok"], 4)

    def test_citation_past_end_of_file_is_range(self):
        # No trailing newline: the script counts split("\n") pieces, so a final newline
        # adds a phantom line and `N+1` would not be reported (see PR notes).
        self.src("src/win.c", numbered(3).rstrip("\n"))
        r, c = self.run_script("`src/win.c:4`")
        self.assertEqual((c["range"], c["ok"]), (1, 0))
        self.assertIn("range (file has 3 lines)", r.stdout)

    def test_last_line_of_file_is_in_range(self):
        self.src("src/win.c", numbered(3).rstrip("\n"))
        _, c = self.run_script("`src/win.c:3`")
        self.assertEqual((c["range"], c["ok"]), (0, 1))

    def test_no_matching_file_is_missing(self):
        self.src("src/win.c", numbered(3))
        r, c = self.run_script("`src/other.c:1`")
        self.assertEqual((c["missing"], c["ok"]), (1, 0))
        self.assertIn("other.c:1  missing", r.stdout)

    def test_directory_suffix_prefers_the_path_that_matches(self):
        self.src("a/win.c", numbered(2))
        self.src("b/src/win.c", numbered(20))
        _, c = self.run_script("`src/win.c:15`")
        self.assertEqual((c["ok"], c["range"]), (1, 0))

    def test_class_near_cited_line_is_ok(self):
        self.src("src/win.c", numbered(30, **{"10": "gtk_foo (AdwBanner *b);"}))
        _, c = self.run_script("| `AdwBanner` | `src/win.c:10` |")
        self.assertEqual((c["ok"], c["drift"], c["gone"]), (1, 0, 0))

    def test_class_window_is_six_lines_either_side(self):
        self.src("src/win.c", numbered(40, **{"26": "AdwBanner"}))
        _, c = self.run_script("AdwBanner `src/win.c:20`", "AdwBanner `src/win.c:32`")
        self.assertEqual((c["ok"], c["drift"]), (2, 0))
        _, c = self.run_script("AdwBanner `src/win.c:19`", "AdwBanner `src/win.c:33`")
        self.assertEqual((c["ok"], c["drift"]), (0, 2))

    def test_class_elsewhere_in_file_is_drift(self):
        self.src("src/win.c", numbered(40, **{"30": "AdwBanner"}))
        r, c = self.run_script("AdwBanner `src/win.c:5`")
        self.assertEqual((c["drift"], c["gone"], c["ok"]), (1, 0, 0))
        self.assertIn("drift: AdwBanner", r.stdout)

    def test_class_absent_from_file_is_gone(self):
        self.src("src/win.c", numbered(10))
        r, c = self.run_script("AdwBanner `src/win.c:5`")
        self.assertEqual((c["gone"], c["drift"]), (1, 0))
        self.assertIn("gone: AdwBanner", r.stdout)

    def test_any_named_class_in_window_is_enough(self):
        self.src("src/win.c", numbered(10, **{"5": "GtkLabel"}))
        _, c = self.run_script("AdwBanner GtkLabel `src/win.c:5`")
        self.assertEqual(c["ok"], 1)

    def test_dotted_blueprint_class_is_accepted(self):
        self.src("ui/win.blp", numbered(10, **{"5": "Adw.Banner {"}))
        _, c = self.run_script("AdwBanner `ui/win.blp:5`")
        self.assertEqual(c["ok"], 1)

    def test_bare_blueprint_class_is_accepted_only_in_blp(self):
        self.src("ui/win.blp", numbered(10, **{"5": "Banner {"}))
        self.src("ui/win.c", numbered(10, **{"5": "Banner {"}))
        _, c = self.run_script("AdwBanner `ui/win.blp:5`")
        self.assertEqual(c["ok"], 1)
        _, c = self.run_script("AdwBanner `ui/win.c:5`")
        self.assertEqual(c["gone"], 1)

    def test_ui_cited_but_blp_present_is_checked_at_the_new_path(self):
        self.src("ui/win.blp", numbered(10, **{"5": "Adw.Banner {"}))
        r, c = self.run_script("AdwBanner `ui/win.ui:5`")
        self.assertEqual((c["ok"], c["missing"]), (1, 0))
        self.assertIn("1 cited file(s) renamed/ported", r.stdout)
        self.assertIn("ui/win.ui -> ui/win.blp", r.stdout)

    def test_rename_never_crosses_between_ui_and_source_kinds(self):
        self.src("src/win.c", numbered(10))
        _, c = self.run_script("`ui/win.ui:5`")
        self.assertEqual((c["missing"], c["ok"]), (1, 0))

    def test_rename_matches_prefixed_stem(self):
        self.src("ui/gnome-win.blp", numbered(10))
        r, c = self.run_script("`ui/win.ui:2`")
        self.assertEqual(c["ok"], 1)
        self.assertIn("renamed/ported", r.stdout)

    def test_git_directory_is_not_searched(self):
        self.src(".git/win.c", numbered(10))
        _, c = self.run_script("`win.c:1`")
        self.assertEqual((c["missing"], c["ok"]), (1, 0))

    def test_show_limits_the_detail_lines(self):
        self.src("src/win.c", numbered(3))
        cites = [f"`gone{i}.c:1`" for i in range(5)]
        r, c = self.run_script(*cites, flags=("--show", "2"))
        self.assertEqual(c["missing"], 5)
        self.assertEqual(sum("missing" in l for l in r.stdout.splitlines()[1:]), 2)

    def test_default_shows_at_most_eight_details(self):
        self.src("src/win.c", numbered(3))
        r, c = self.run_script(*[f"`gone{i}.c:1`" for i in range(12)])
        self.assertEqual(c["missing"], 12)
        self.assertEqual(sum("audit line" in l for l in r.stdout.splitlines()), 8)

    def test_detail_reports_audit_line_number(self):
        self.src("src/win.c", numbered(3))
        r, _ = self.run_script("intro", "", "`src/none.c:9`")
        self.assertIn("audit line 3: src/none.c:9  missing", r.stdout)

    def test_audit_without_citations_reports_zero(self):
        r, c = self.run_script("just prose")
        self.assertEqual(r.returncode, 0)
        self.assertEqual(sum(c.values()), 0)
        self.assertIn("0 citations", r.stdout)


if __name__ == "__main__":
    unittest.main()
