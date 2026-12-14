#!/bin/bash
# check-icons.sh — validate symbolic icon names used in a GTK4/libadwaita app
# against the Adwaita icon catalog in this repo (reference/icons.md).
#
# Usage: scripts/check-icons.sh [--exclude PATTERN] [--include-tests] [--no-default-excludes] [path-to-app-source]   (default: .)
# Exit:  0 = all icons valid, 1 = unknown icons found
set -euo pipefail

SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CATALOG="$SPEC_DIR/reference/icons.md"

# Options (also passed down by lint-app.sh)
#   --exclude PATTERN       skip a directory: a name (vendor) or, with a "/", a path relative to the target
#   --include-tests         scan tests/, test/ too (skipped by default: fixtures and unit tests use fake icon names)
#   --no-default-excludes   scan everything except build output
TARGET="."; include_tests=0; default_excludes=1; user_excludes=()
while [ $# -gt 0 ]; do
  case "$1" in
    --exclude) user_excludes+=("${2:?--exclude needs a pattern}"); shift 2 ;;
    --include-tests) include_tests=1; shift ;;
    --no-default-excludes) default_excludes=0; shift ;;
    --*) echo "check-icons: unknown option $1" >&2; exit 2 ;;
    *) TARGET="$1"; shift ;;
  esac
done

[ -f "$CATALOG" ] || { echo "error: icon catalog not found at $CATALOG" >&2; exit 2; }

# Icon names in the catalog: markdown lines like "- `go-next-symbolic`"
# shellcheck disable=SC2016  # backticks are literal markdown
known=$({ grep -oE '`[a-z0-9][a-z0-9.-]*-symbolic`' "$CATALOG" | tr -d '`'
  # built into GTK itself (gtk/gtk/icons/), valid in any GTK4 app although absent from adwaita-icon-theme
  echo info-outline-symbolic; } | sort -u)

excl_names=(build _build .git target .flatpak-builder node_modules)
excl_paths=()
if [ "$default_excludes" = 1 ]; then
  excl_names+=(vendor third_party subprojects po)
  [ "$include_tests" = 1 ] || excl_names+=(tests test testing)
fi
for u in "${user_excludes[@]}"; do
  case "$u" in */*) excl_paths+=("${u#./}") ;; *) excl_names+=("$u") ;; esac
done
prune=()
for n in "${excl_names[@]}"; do prune+=(-name "$n" -o); done
for pth in "${excl_paths[@]}"; do prune+=(-path "$TARGET/${pth%/}" -o); done
FILES=$(mktemp); trap 'rm -f "$FILES"' EXIT
find "$TARGET" \( "${prune[@]}" -false \) -prune -o -type f \
  \( -name '*.blp' -o -name '*.ui' -o -name '*.xml' -o -name '*.py' -o -name '*.rs' -o -name '*.c' -o -name '*.h' \
     -o -name '*.vala' -o -name '*.js' -o -name '*.ts' \) -print0 > "$FILES"

# Icon references: a quoted string ("x-symbolic", 'x-symbolic') or XML text (>x-symbolic<) on a line that
# is not a comment. Docstring prose and placeholders like icon-name-symbolic are not quoted exactly, or are listed here.
used=$(xargs -0 -r grep -HnE "[\"'>][A-Za-z0-9][A-Za-z0-9.-]*-symbolic[\"'<]" < "$FILES" 2>/dev/null \
  | grep -vE '^[^:]*:[0-9]+:[[:space:]]*(#|//|\*|/\*|<!--)' \
  | grep -oE "[\"'>][A-Za-z0-9][A-Za-z0-9.-]*-symbolic[\"'<]" | sed -E "s/^.//; s/.\$//" \
  | grep -vE '[A-Z]' | grep -vxE 'icon-name-symbolic|name-symbolic|my-icon-symbolic|some-icon-symbolic' | sort -u || true)  # names with capitals are app-ids/identifiers, not icons

[ -n "$used" ] || { echo "no symbolic icon references found under $TARGET"; exit 0; }

missing=$(comm -23 <(echo "$used") <(echo "$known"))

# App's own shipped symbolic icons (anywhere in the tree) are fine even if not in Adwaita
own=$(find "$TARGET" \( -name '*-symbolic.svg' -o -name '*-symbolic.svg.in' -o -name '*-symbolic.symbolic.png' \) -not -path '*/.git/*' 2>/dev/null \
  | sed 's|.*/||; s/\.svg\.in$//; s/\.svg$//; s/\.symbolic\.png$//' | sort -u)
[ -n "$own" ] && missing=$(comm -23 <(echo "$missing") <(echo "$own"))

total=$(echo "$used" | wc -l)
if [ -z "$missing" ]; then
  echo "OK: all $total symbolic icon names found in Adwaita catalog"
  exit 0
fi

# Names that older Adwaita shipped (symbolic/emblems/, so they resolve on a GNOME <= 46 host) but that were
# removed upstream: adwaita-icon-theme commit "symbolic: remove emblems" (2024-11-13, in 47+). A GNOME 47+
# runtime does not have them, so they are findings with a replacement, not "unknown" names.
legacy_replacement() {
  case "$1" in
    emblem-ok-symbolic|emblem-default-symbolic) echo object-select-symbolic ;;
    emblem-favorite-symbolic) echo starred-symbolic ;;
    emblem-synchronizing-symbolic) echo view-refresh-symbolic ;;
    emblem-documents-symbolic|emblem-music-symbolic|emblem-photos-symbolic|emblem-shared-symbolic|emblem-videos-symbolic) echo "(none; bundle your own)" ;;
  esac
}

echo "Unknown icons (not in Adwaita catalog or app's data/icons):"
while IFS= read -r icon; do
  [ -z "$icon" ] && continue
  echo "  ✗ $icon"
  repl=$(legacy_replacement "$icon")
  if [ -n "$repl" ]; then
    echo "      legacy: shipped by adwaita-icon-theme <= 46 only (removed in 47, 'symbolic: remove emblems'); use $repl"
    continue
  fi
  # Suggest close matches by shared prefix words
  stem=$(echo "$icon" | sed 's/-symbolic$//' | cut -d- -f1)
  suggestions=$(echo "$known" | grep -m3 -- "$stem" || true)
  [ -n "$suggestions" ] && echo "$suggestions" | sed 's/^/      maybe: /'
done <<< "$missing"
echo
echo "$(echo "$missing" | grep -c .) unknown of $total used. If an icon ships with the app, add the *-symbolic.svg to the tree."
exit 1
