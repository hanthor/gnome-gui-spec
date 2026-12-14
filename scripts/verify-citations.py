#!/usr/bin/env python3
"""verify-citations.py — re-check `file:line` citations in an audit against a source checkout.

Usage: scripts/verify-citations.py audits/<app>-scan.md /path/to/clone [--show N]

For each citation (`path/file.ext:N`, `file.ext | N`, `file.ext line N`) it reports:
  ok         file exists, line is in range, and any widget class named on the same
             audit line appears within +-6 lines of the cited line
  drift      file exists, class still used in the file, but not near the cited line
  gone       file exists but the named class no longer appears in it
  (a cited file that only exists under a new name/extension is checked at its new
  path and listed as renamed/ported; its line numbers refer to the old revision)
  missing    no matching file anywhere in the checkout
  range      cited line is past the end of the file
Heuristic: a class named on a table row is assumed to be the thing cited at that
line. Treat `drift` as "line numbers stale, pattern probably intact" and
`gone`/`renamed`/`missing` as "needs a human look". Exit code is always 0.
"""
import os, re, subprocess, sys

def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    show = 8
    if '--show' in sys.argv:
        show = int(sys.argv[sys.argv.index('--show') + 1]); args = [a for a in args if a != str(show)]
    if len(args) != 2:
        sys.exit(__doc__)
    audit, repo = args
    files = {}
    for root, dirs, fs in os.walk(repo):
        dirs[:] = [d for d in dirs if d != '.git']
        for f in fs:
            files.setdefault(f, []).append(os.path.join(root, f))
    cite = re.compile(r'([\w./-]+\.(?:ui|blp|c|vala|rs|py|js|xml|in|css))(?:`?\s*:|`?\s*\|\s*:?|\s+lines?\s*)(\d+)(?:[–-](\d+))?')
    cls = re.compile(r'\b(?:Adw|Gtk|Gsv|Panel|Vte|Shumate)[A-Z][A-Za-z]+\b')
    cache = {}
    def text(p):
        if p not in cache:
            cache[p] = open(p, encoding='utf8', errors='replace').read().split('\n')
        return cache[p]
    counts = {k: 0 for k in ('ok', 'drift', 'gone', 'missing', 'range')}
    detail = []; renames = set()
    for ln, line in enumerate(open(audit, encoding='utf8'), 1):
        for m in cite.finditer(line):
            name, a, b = m.group(1), int(m.group(2)), m.group(3)
            base = os.path.basename(name)
            cands = [p for p in files.get(base, []) if p.endswith(name.lstrip('./'))] or files.get(base, [])
            renamed = False
            if not cands:
                stem = os.path.splitext(base)[0]
                for k in list(files):
                    if k.rsplit('.', 1)[0] in (stem,) or k.rsplit('.', 1)[0].endswith('-' + stem):
                        if k.endswith(('.blp', '.ui')) == base.endswith(('.blp', '.ui')):
                            cands, renamed = files[k], True; break
            if not cands:
                counts['missing'] += 1; detail.append((ln, name, a, 'missing')); continue
            src = text(cands[0])
            if a > len(src):
                counts['range'] += 1; detail.append((ln, name, a, f'range (file has {len(src)} lines)')); continue
            if renamed:
                renames.add((name, os.path.relpath(cands[0], repo)))
            names = set(cls.findall(line))
            if names:
                lo, hi = max(0, a - 7), min(len(src), (int(b) if b else a) + 6)
                window, whole = '\n'.join(src[lo:hi]), '\n'.join(src)
                dotted = lambda n: re.sub(r'^(Adw|Gtk|Gsv|Panel|Vte|Shumate)', r'\1.', n)
                bare = lambda n, t: bool(re.search(r'\b' + re.sub(r'^(Adw|Gtk|Gsv|Panel|Vte|Shumate)', '', n) + r'\b', t)) if cands[0].endswith('.blp') else False
                has = lambda n, t: n in t or dotted(n) in t or bare(n, t)
                if not any(has(n, window) for n in names):
                    anywhere = any(has(n, whole) for n in names)
                    k = 'drift' if anywhere else 'gone'
                    counts[k] += 1; detail.append((ln, name, a, k + ': ' + ','.join(sorted(names)[:3]))); continue
            counts['ok'] += 1
    total = sum(counts.values())
    commit = subprocess.run(['git', '-C', repo, 'log', '-1', '--format=%h %ad', '--date=short'], capture_output=True, text=True).stdout.strip()
    print(f'{os.path.basename(audit)} vs {commit}: {total} citations ' + ' '.join(f'{k}={v}' for k, v in counts.items()))
    if renames:
        print('   %d cited file(s) renamed/ported, e.g. %s' % (len(renames), ', '.join('%s -> %s' % r for r in sorted(renames)[:3])))
    for d in detail[:show]:
        print('   audit line %d: %s:%d  %s' % d)

main()
