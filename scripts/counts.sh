#!/usr/bin/env bash
# counts.sh — single source of truth for every number quoted in the docs.
#
# Usage:
#   scripts/counts.sh            print key=value lines
#   scripts/counts.sh --json     print JSON
#   scripts/counts.sh --check    fail (exit 1) if any doc quotes a different number
#
# Definitions (change them here, nowhere else):
#   skills      directories under skills/ that contain SKILL.md
#   components  *.md files under components/
#   hig_pages   *.md files under reference/hig/
#   audits      audits/*.md except TEMPLATE.md and audit-framework.md
#   icons       distinct backticked *-symbolic names in reference/icons.md
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

skills=$(find skills -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l)
components=$(find components -maxdepth 1 -name '*.md' | wc -l)
hig_pages=$(find reference/hig -maxdepth 1 -name '*.md' | wc -l)
audits=$(find audits -maxdepth 1 -name '*.md' ! -name TEMPLATE.md ! -name audit-framework.md | wc -l)
# shellcheck disable=SC2016  # backticks are literal markdown
icons=$(grep -oE '`[a-z0-9][a-z0-9.-]*-symbolic`' reference/icons.md | sort -u | wc -l)
# normalize whitespace from wc on some platforms
skills=$((skills)); components=$((components)); hig_pages=$((hig_pages)); audits=$((audits)); icons=$((icons))

case "${1:-}" in
  "")
    printf 'skills=%s\ncomponents=%s\nhig_pages=%s\naudits=%s\nicons=%s\n' \
      "$skills" "$components" "$hig_pages" "$audits" "$icons" ;;
  --json)
    printf '{"skills":%s,"components":%s,"hig_pages":%s,"audits":%s,"icons":%s}\n' \
      "$skills" "$components" "$hig_pages" "$audits" "$icons" ;;
  --check)
    status=0
    # Files whose prose quotes counts. Audits and the HIG mirror are excluded on purpose.
    docs=(README.md SKILL.md INDEX.md ONBOARD.md AGENTS.md QUICKSTART.md COMPONENT-LIBRARY.md
          GNOME-AGENT-GUIDE.md INTENT-MAP.md package.json
          reference/README.md reference/app-architecture.md reference/anti-patterns.md reference/icons.md)
    # "<number> <noun>" claims. noun -> expected value
    check() { # $1=file $2=regex(ERE, number in group 1) $3=expected $4=label
      local f="$1" re="$2" want="$3" label="$4" line n
      while IFS= read -r line; do
        [ -z "$line" ] && continue
        n=$(echo "$line" | grep -oE "$re" | grep -oE '[0-9]+' | head -1)
        if [ -n "$n" ] && [ "$n" != "$want" ]; then
          echo "DRIFT $f: says $n $label, scripts/counts.sh says $want  ->  ${line:0:110}"
          status=1
        fi
      done < <(grep -nE "$re" "$f" || true)
    }
    for f in "${docs[@]}"; do
      [ -f "$f" ] || continue
      check "$f" '\b[0-9]+[ -](pattern |focused )?skills?\b'                       "$skills"     skills
      check "$f" '\b[0-9]+[ -](component|widget)( files?|s)?\b'                    "$components" components
      check "$f" '\b[0-9]+ (mirrored |GNOME )?HIG pages\b'                         "$hig_pages"  "HIG pages"
      check "$f" '\b[0-9]+[ -](real-app |app |pattern )?audits\b'                  "$audits"     audits
      check "$f" '\b[0-9]+ (audited apps|apps audited)\b'                          "$audits"     "audited apps"
      check "$f" '\b[0-9]+[ -](Adwaita |symbolic )*icons?\b'                       "$icons"      icons
      check "$f" '[Ss]kills \([0-9]+\)'                                           "$skills"     "skills (heading)"
      check "$f" '[Cc]omponents \([0-9]+'                                          "$components" "components (heading)"
      check "$f" '[Aa]udits \([0-9]+\)'                                           "$audits"     "audits (heading)"
    done
    # Directory listings must be exhaustive: every skill dir is mentioned in INDEX.md and SKILL.md/README.
    for d in skills/*/; do
      s=$(basename "$d")
      grep -q "skills/$s/" INDEX.md || { echo "DRIFT INDEX.md: skill '$s' not listed"; status=1; }
    done
    for c in components/*.md; do
      grep -q "$c" COMPONENT-LIBRARY.md || { echo "DRIFT COMPONENT-LIBRARY.md: $c not indexed"; status=1; }
    done
    if [ "$status" = 0 ]; then
      echo "counts: docs agree (skills=$skills components=$components hig_pages=$hig_pages audits=$audits icons=$icons)"
    fi
    exit "$status" ;;
  *) echo "usage: $0 [--json|--check]" >&2; exit 2 ;;
esac
