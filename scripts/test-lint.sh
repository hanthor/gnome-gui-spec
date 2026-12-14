#!/bin/bash
# test-lint.sh — regression test for lint-app.sh / check-icons.sh against tests/fixtures/*.
# Every rule has a bad fixture (must be reported) and a good one (must stay quiet). Run by CI.
# Usage: scripts/test-lint.sh      Exit: 0 = all assertions hold
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LINT="$ROOT/scripts/lint-app.sh"; ICONS="$ROOT/scripts/check-icons.sh"; FX="$ROOT/tests/fixtures"
OUT=$(mktemp); trap 'rm -f "$OUT"' EXIT
failed=0; n=0
ok()   { n=$((n + 1)); }
bad()  { n=$((n + 1)); failed=$((failed + 1)); echo "FAIL: $1" >&2; }
# fails <name> <cmd...>: command must exit non-zero, output kept in $OUT
fails() { local name=$1; shift; if "$@" >"$OUT" 2>&1; then bad "$name: expected findings (exit 1), got clean"; else ok; fi; }
# clean <name> <cmd...>: command must exit 0
clean() { local name=$1; shift; if "$@" >"$OUT" 2>&1; then ok; else bad "$name: expected clean, got findings"; sed 's/^/    /' "$OUT" >&2; fi; }
# has/hasnt <name> <regex>: look in the last output
has()   { if grep -qE -- "$2" "$OUT"; then ok; else bad "$1: output lacks /$2/"; fi; }
hasnt() { if grep -qE -- "$2" "$OUT"; then bad "$1: output must not contain /$2/"; else ok; fi; }

# --- baseline ---
fails bad "$LINT" "$FX/bad"
has bad 'AdwFlap is deprecated'; has bad 'AdwMessageDialog is deprecated'; has bad 'dim-label'
clean good "$LINT" "$FX/good"
clean winsize "$LINT" "$FX/winsize-wide"; has winsize 'width-request 640'

# --- .dim-label vs libadwaita floor ---
clean dim-old "$LINT" "$FX/dimlabel-old"; has dim-old 'warning: .dim-label'
fails dim-new "$LINT" "$FX/dimlabel-new"; has dim-new 'app targets libadwaita 1.7'
fails dim-rt "$LINT" "$FX/dimlabel-runtime"; has dim-rt 'app targets libadwaita 1.7'

# --- S8: no declared floor -> newest stable, said in the output ---
fails floor-none "$LINT" "$FX/dimlabel-none"; has floor-none 'floor ASSUMED'; has floor-none 'assuming the newest stable'
has floor-none 'app targets libadwaita 1.10, assumed'
clean floor-flag "$LINT" --adw-floor 1.6 "$FX/dimlabel-none"; has floor-flag 'floor: 1.6 — --adw-floor'
clean floor-runtime-flag "$LINT" --flatpak-runtime 47 "$FX/dimlabel-none"; has floor-runtime-flag 'floor: 1.6 — --flatpak-runtime 47'

# --- S1: pick the right manifest in a monorepo; S6: do not scan siblings/vendored trees ---
fails mono "$LINT" "$FX/monorepo"
has mono 'floor: 1.9 — Flatpak runtime-version 50'; has mono 'using: .*org.example.Mono.json \(app-id org.example.Mono matches'
has mono '2 Flatpak manifests in scope'; has mono 'app targets libadwaita 1.9'
hasnt mono 'frontends/xfce/dialog.py|frontends/kde/main.cpp|fisherman/helper.py|tests/test_icons.py'
has mono 'skipped: frontends/xfce'; has mono 'skipped: git submodules'
hasnt mono 'filesystem=host'                      # the KDE manifest's permissions are not this app's
clean mono-manifest "$LINT" --manifest "$FX/monorepo/flatpak/org.example.Mono.Devel.json" "$FX/monorepo"
has mono-manifest 'floor: 1.5'; has mono-manifest '\(--manifest\)'
fails mono-all "$LINT" --no-default-excludes "$FX/monorepo"
has mono-all 'frontends/xfce/dialog.py'; has mono-all 'fisherman/helper.py'
fails mono-incl-tests "$LINT" --include-tests "$FX/monorepo"
has mono-incl-tests 'bluefin-symbolic'
fails mono-exclude "$LINT" --exclude flatpak "$FX/monorepo"
has mono-exclude 'skipped: flatpak/ \(--exclude\)'; has mono-exclude 'floor: 1.10 .*none declared'

# --- S3: ellipsis only in strings that reach the UI ---
fails ellipsis-bad "$LINT" "$FX/ellipsis-bad"
has ellipsis-bad 'window.blp:4'; has ellipsis-bad 'app.py:2'; has ellipsis-bad 'app.py:3'; has ellipsis-bad 'app.py:4'
clean ellipsis-good "$LINT" "$FX/ellipsis-good"

# --- S5: hex/rgb in CSS strings in code; @named colours noted ---
fails colors-bad "$LINT" "$FX/colors-bad"
has colors-bad 'app.py:3.*#ffffff'; has colors-bad 'app.js:1.*#3584e4'; has colors-bad '@named_color is the older spelling'
clean colors-good "$LINT" "$FX/colors-good"; hasnt colors-good 'older spelling'

# --- S4: modal Adw.Window / Gtk.Window as a dialog, gated on the libadwaita floor ---
fails dialogs-bad "$LINT" "$FX/dialogs-bad"
has dialogs-bad 'dialog.blp:5: template .ExampleConfirm: Adw.Window \{ modal: true'; has dialogs-bad 'about.py:5:class ExampleOutput\(Adw.Window\)'
has dialogs-bad 'use AdwDialog'
clean dialogs-good "$LINT" "$FX/dialogs-good"
clean dialogs-old "$LINT" "$FX/dialogs-old"; has dialogs-old 'warning: dialog-like windows; AdwDialog needs libadwaita 1.5'

# --- S7: ScrolledWindow around AdwPreferencesPage, hidden duplicate relays (note), empty gschema ---
fails structure-bad "$LINT" "$FX/structure-bad"
has structure-bad 'page.blp:5: ScrolledWindow .*PreferencesPage'; has structure-bad 'btn_next is an always-hidden Button in 3 files'
has structure-bad 'empty gschema'
clean structure-good "$LINT" "$FX/structure-good"; hasnt structure-good 'always-hidden|empty gschema'

# --- S2: icons ---
clean icons-good "$ICONS" "$FX/icons-good"; has icons-good 'OK: all 2 symbolic'
fails icons-bad "$ICONS" "$FX/icons-bad"
has icons-bad 'emblem-ok-symbolic'; has icons-bad 'use object-select-symbolic'; has icons-bad 'not-a-real-symbolic'
hasnt icons-bad 'icon-name-symbolic|star-symbolic|bluefin-symbolic'
fails icons-tests "$ICONS" --include-tests "$FX/icons-bad"; has icons-tests 'star-symbolic'

echo "test-lint: $((n - failed))/$n assertions passed"
[ "$failed" = 0 ]
