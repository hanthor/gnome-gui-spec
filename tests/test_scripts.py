#!/usr/bin/env python3
"""Unit tests for scripts/validate.py and scripts/verify-citations.py.

validate.py resolves the repo root from its own location, so each test copies
it into a throwaway tree and runs it there. Stdlib only.

Usage: python3 -I -m unittest discover -s tests -p 'test_scripts.py'
"""
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
VALIDATE = os.path.join(REPO, 'scripts', 'validate.py')
CITATIONS = os.path.join(REPO, 'scripts', 'verify-citations.py')

GOOD_SKILL = (
    '---\nname: {name}\n'
    'description: "Teaches a routable thing for tests. Use when a test needs a valid skill."\n'
    '---\n# {name}\n'
)


def run(*args, cwd=None):
    return subprocess.run([sys.executable, '-I', *args], capture_output=True, text=True, cwd=cwd)


class ValidateTree(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, self.root)
        os.makedirs(os.path.join(self.root, 'scripts'))
        shutil.copy(VALIDATE, os.path.join(self.root, 'scripts', 'validate.py'))
        self.write('SKILL.md', GOOD_SKILL.format(name='root-skill'))
        os.makedirs(os.path.join(self.root, 'skills'))

    def write(self, rel, text):
        path = os.path.join(self.root, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'w', encoding='utf8') as f:
            f.write(text)

    def validate(self):
        return run(os.path.join(self.root, 'scripts', 'validate.py'))

    def test_clean_tree_passes_and_counts_files(self):
        self.write('skills/a/SKILL.md', GOOD_SKILL.format(name='skill-a'))
        r = self.validate()
        self.assertEqual(r.returncode, 0, r.stdout)
        self.assertIn('validate: ok (2 skill files', r.stdout)

    def test_missing_frontmatter(self):
        self.write('skills/a/SKILL.md', '# no frontmatter\n')
        r = self.validate()
        self.assertEqual(r.returncode, 1)
        self.assertIn('skills/a/SKILL.md: no YAML frontmatter', r.stdout)

    def test_skill_directory_without_skill_md(self):
        os.makedirs(os.path.join(self.root, 'skills', 'empty'))
        r = self.validate()
        self.assertEqual(r.returncode, 1)
        self.assertIn('skills/empty/SKILL.md: missing SKILL.md', r.stdout)

    def test_name_must_be_kebab_case(self):
        self.write('skills/a/SKILL.md', GOOD_SKILL.format(name='Bad_Name'))
        r = self.validate()
        self.assertEqual(r.returncode, 1)
        self.assertIn('name "Bad_Name" is not kebab-case', r.stdout)

    def test_duplicate_names_reported(self):
        self.write('skills/a/SKILL.md', GOOD_SKILL.format(name='root-skill'))
        r = self.validate()
        self.assertEqual(r.returncode, 1)
        self.assertIn('duplicate name "root-skill" (also SKILL.md)', r.stdout)

    def test_description_rules(self):
        cases = {
            'too short': ('description: Use when short', 'description too short to route on'),
            'no trigger': ('description: "' + 'x' * 70 + '"', 'description has no trigger'),
            'unquoted colon': (
                'description: Teaches things: and then Use when you need them for a long enough text',
                'unquoted description has ": "',
            ),
            'too long': ('description: "Use when ' + 'x' * 1100 + '"', 'description over 1024 chars'),
        }
        for label, (line, expected) in cases.items():
            with self.subTest(label):
                self.write('skills/a/SKILL.md', f'---\nname: skill-a\n{line}\n---\n# a\n')
                r = self.validate()
                self.assertEqual(r.returncode, 1, r.stdout)
                self.assertIn(expected, r.stdout)

    def test_missing_frontmatter_key(self):
        self.write('skills/a/SKILL.md', '---\nname: skill-a\n---\n# a\n')
        r = self.validate()
        self.assertEqual(r.returncode, 1)
        self.assertIn('frontmatter missing "description"', r.stdout)

    def test_broken_link_and_missing_anchor(self):
        self.write('docs/b.md', '# Real Heading\n')
        self.write('docs/a.md', '[ok](b.md) [ok2](b.md#real-heading) [bad](gone.md) [anchor](b.md#nope)\n')
        r = self.validate()
        self.assertEqual(r.returncode, 1)
        self.assertIn('docs/a.md: broken link -> gone.md', r.stdout)
        self.assertIn('docs/a.md: missing anchor -> b.md#nope', r.stdout)
        self.assertNotIn('b.md#real-heading', r.stdout)

    def test_links_ignored_in_code_fences_urls_and_images(self):
        self.write(
            'docs/a.md',
            '```\n[x](missing.md)\n```\n[u](https://example.com/x) [m](mailto:a@b.c) ![i](missing.png)\n',
        )
        r = self.validate()
        self.assertEqual(r.returncode, 0, r.stdout)

    def test_same_file_anchor(self):
        self.write('docs/a.md', '# Top\n[here](#top) [bad](#nope)\n')
        r = self.validate()
        self.assertIn('docs/a.md: missing anchor -> #nope', r.stdout)
        self.assertNotIn('#top', r.stdout)

    def test_mirrored_hig_is_not_link_checked(self):
        self.write('reference/hig/page.md', '[bad](nowhere.md)\n')
        r = self.validate()
        self.assertEqual(r.returncode, 0, r.stdout)

    def test_backticked_paths_in_nav_docs(self):
        self.write('components/real.md', '# real\n')
        self.write(
            'INDEX.md',
            '`components/real.md` `components/ghost.md` `components/<name>.md` `skills/*/x.md`\n',
        )
        r = self.validate()
        self.assertEqual(r.returncode, 1)
        self.assertIn('INDEX.md: path `components/ghost.md` does not exist', r.stdout)
        self.assertNotIn('real.md', r.stdout)
        self.assertNotIn('<name>', r.stdout)
        self.assertNotIn('*', r.stdout)

    def test_trailing_punctuation_stripped_from_path(self):
        self.write('components/real.md', '# real\n')
        self.write('INDEX.md', 'See `components/real.md`.\n')
        self.assertEqual(self.validate().returncode, 0)

    def test_paths_only_checked_in_nav_docs(self):
        self.write('docs/other.md', '`components/ghost.md`\n')
        self.assertEqual(self.validate().returncode, 0)

    def test_repeated_problem_is_reported_once(self):
        self.write('docs/a.md', '[bad](gone.md)\n[bad](gone.md)\n')
        r = self.validate()
        self.assertEqual(r.stdout.count('broken link -> gone.md'), 1)
        self.assertIn('validate: 1 problem(s)', r.stdout)


class ValidateRepo(unittest.TestCase):
    def test_this_repository_validates(self):
        r = run(VALIDATE)
        self.assertEqual(r.returncode, 0, r.stdout)


class VerifyCitations(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, self.dir)
        self.src = os.path.join(self.dir, 'src')
        os.makedirs(os.path.join(self.src, 'app'))
        self.audit = os.path.join(self.dir, 'x-scan.md')

    def source(self, rel, lines):
        with open(os.path.join(self.src, rel), 'w', encoding='utf8') as f:
            f.write('\n'.join(lines) + '\n')

    def check(self, audit_text, *extra):
        with open(self.audit, 'w', encoding='utf8') as f:
            f.write(audit_text)
        r = run(CITATIONS, self.audit, self.src, *extra)
        self.assertEqual(r.returncode, 0, r.stderr)
        return r.stdout

    def test_usage_without_arguments_exits_nonzero(self):
        r = run(CITATIONS)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn('Usage: scripts/verify-citations.py', r.stderr)

    def test_ok_when_class_near_line(self):
        self.source('app/win.py', ['import x'] * 9 + ['w = Adw.HeaderBar()'] + ['pass'] * 5)
        out = self.check('`app/win.py:10` uses AdwHeaderBar\n')
        self.assertIn('1 citations ok=1 drift=0 gone=0 missing=0 range=0', out)

    def test_drift_when_class_elsewhere_in_file(self):
        self.source('app/win.py', ['pass'] * 40 + ['w = Adw.HeaderBar()'])
        out = self.check('`app/win.py:5` uses AdwHeaderBar\n')
        self.assertIn('ok=0 drift=1 gone=0', out)
        self.assertIn('audit line 1: app/win.py:5  drift: AdwHeaderBar', out)

    def test_gone_when_class_absent(self):
        self.source('app/win.py', ['pass'] * 20)
        out = self.check('`app/win.py:5` uses AdwHeaderBar\n')
        self.assertIn('ok=0 drift=0 gone=1', out)

    def test_missing_file(self):
        out = self.check('`app/nothere.py:5`\n')
        self.assertIn('missing=1', out)
        self.assertIn('audit line 1: app/nothere.py:5  missing', out)

    def test_range_past_end_of_file(self):
        self.source('app/win.py', ['pass'] * 3)
        out = self.check('`app/win.py:99`\n')
        self.assertIn('range=1', out)
        self.assertIn('range (file has ', out)

    def test_citation_without_class_is_ok(self):
        self.source('app/win.py', ['pass'] * 3)
        out = self.check('`app/win.py:2` is the entry point\n')
        self.assertIn('ok=1', out)

    def test_line_range_widens_window(self):
        lines = ['pass'] * 30
        lines[24] = 'w = Adw.HeaderBar()'  # line 25
        self.source('app/win.py', lines)
        near = self.check('`app/win.py:12-20` AdwHeaderBar\n')
        self.assertIn('ok=1', near)
        far = self.check('`app/win.py:12` AdwHeaderBar\n')
        self.assertIn('drift=1', far)

    def test_blueprint_bare_class_name_matches(self):
        self.source('app/win.blp', ['template $Win : Adw.ApplicationWindow {', '  HeaderBar {}', '}'])
        out = self.check('`app/win.blp:2` AdwHeaderBar\n')
        self.assertIn('ok=1', out)

    def test_renamed_file_reported(self):
        self.source('app/win.blp', ['  HeaderBar {}'] * 3)
        out = self.check('`app/win.ui:2` AdwHeaderBar\n')
        self.assertIn('1 cited file(s) renamed/ported', out)
        self.assertIn('app/win.ui -> app/win.blp', out)

    def test_pipe_and_lines_citation_forms(self):
        self.source('app/win.py', ['pass'] * 10)
        out = self.check('| win.py | 3 |\nwin.py line 4\nwin.py lines 5\n')
        self.assertIn('3 citations ok=3', out)

    def test_show_limits_detail_lines(self):
        audit = ''.join(f'`app/nothere{i}.py:1`\n' for i in range(5))
        out = self.check(audit, '--show', '2')
        self.assertEqual(out.count('  missing'), 2)
        self.assertIn('missing=5', out)


if __name__ == '__main__':
    unittest.main()
