#!/usr/bin/env python3
"""validate.py — repo self-checks used by CI.

  1. YAML frontmatter on SKILL.md and every skills/*/SKILL.md (name, description with a trigger)
  2. Relative markdown links and #anchors resolve (all .md except the mirrored HIG)
  3. Backticked repo paths in the router/index docs exist (skills/..., components/..., scripts/...)

Usage: scripts/validate.py   (run from anywhere). Exit 1 on any problem.
Stdlib only.
"""
import os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
errors = []
def err(msg): errors.append(msg)

def read(p):
    with open(os.path.join(ROOT, p), encoding='utf8') as f: return f.read()

# ---- 1. frontmatter ---------------------------------------------------------
skill_files = ['SKILL.md'] + sorted(
    os.path.join('skills', d, 'SKILL.md') for d in os.listdir(os.path.join(ROOT, 'skills'))
    if os.path.isdir(os.path.join(ROOT, 'skills', d)))
names = {}
for p in skill_files:
    if not os.path.exists(os.path.join(ROOT, p)):
        err(f'{p}: missing SKILL.md'); continue
    t = read(p)
    m = re.match(r'---\n(.*?)\n---\n', t, re.S)
    if not m: err(f'{p}: no YAML frontmatter'); continue
    fm = {}
    for line in m.group(1).split('\n'):
        k, _, v = line.partition(':')
        if _ and k.strip(): fm[k.strip()] = v.strip()
    for key in ('name', 'description'):
        if not fm.get(key): err(f'{p}: frontmatter missing "{key}"')
    n, d = fm.get('name', ''), fm.get('description', '')
    if n and not re.fullmatch(r'[a-z0-9]+(-[a-z0-9]+)*', n): err(f'{p}: name "{n}" is not kebab-case')
    if n in names: err(f'{p}: duplicate name "{n}" (also {names[n]})')
    names[n] = p
    if d and d[0] not in '"\'' and ': ' in d: err(f'{p}: unquoted description has ": " (YAML reads it as a nested mapping); quote the value')
    if d and len(d) < 60: err(f'{p}: description too short to route on ({len(d)} chars)')
    if d and not re.search(r'\buse (when|this|for|to)\b', d, re.I): err(f'{p}: description has no trigger ("Use when ...")')
    if len(d) > 1024: err(f'{p}: description over 1024 chars')

# ---- 2. links ---------------------------------------------------------------
def slugs(path):
    out = set()
    for line in read(path).split('\n'):
        m = re.match(r'#{1,6}\s+(.*)', line)
        if m:
            h = re.sub(r'[`*_]|<[^>]+>', '', m.group(1)).strip().lower()
            out.add(re.sub(r'\s', '-', re.sub(r'[^\w\s-]', '', h)))
    return out

md_files = []
for dp, dn, fn in os.walk(ROOT):
    dn[:] = [d for d in dn if d not in ('.git', 'node_modules')]
    rel = os.path.relpath(dp, ROOT)
    if rel.startswith(os.path.join('reference', 'hig')): continue
    for f in fn:
        if f.endswith('.md'): md_files.append(os.path.normpath(os.path.join(rel, f)))

link = re.compile(r'(?<!\!)\[[^\]]*\]\(([^)\s]+)(?:\s+"[^"]*")?\)')
for p in md_files:
    text = re.sub(r'```.*?```', '', read(p), flags=re.S)   # ignore code fences
    for m in link.finditer(text):
        target = m.group(1)
        if re.match(r'(https?:|mailto:|tel:)', target): continue
        path, _, anchor = target.partition('#')
        full = os.path.normpath(os.path.join(ROOT, os.path.dirname(p), path)) if path else os.path.join(ROOT, p)
        if not os.path.exists(full):
            err(f'{p}: broken link -> {target}'); continue
        if anchor and full.endswith('.md') and anchor not in slugs(os.path.relpath(full, ROOT)):
            err(f'{p}: missing anchor -> {target}')

# ---- 3. backticked repo paths in navigation docs ----------------------------
nav_docs = ['SKILL.md', 'INDEX.md', 'README.md', 'ONBOARD.md', 'QUICKSTART.md', 'AGENTS.md', 'COMPONENT-LIBRARY.md']
ref = re.compile(r'`((?:skills|components|tokens|reference|scripts|audits)/[A-Za-z0-9_./-]+)`')
for p in nav_docs:
    if not os.path.exists(os.path.join(ROOT, p)): continue
    for m in ref.finditer(read(p)):
        path = m.group(1).rstrip('.,')
        if '<' in path or '*' in path: continue
        if not os.path.exists(os.path.join(ROOT, path)): err(f'{p}: path `{path}` does not exist')

if errors:
    print('\n'.join(sorted(set(errors))))
    print(f'\nvalidate: {len(set(errors))} problem(s)')
    sys.exit(1)
print(f'validate: ok ({len(skill_files)} skill files, {len(md_files)} markdown files)')
