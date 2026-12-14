#!/bin/bash
# lint-app.sh — quick HIG/infrastructure lint for a GTK4/libadwaita app.
# Runs the checks that are automatable; the rest need skills/hig-audit.
#
# Usage: scripts/lint-app.sh [path-to-app-source]   (default: .)
# Exit:  0 = clean, 1 = findings
set -uo pipefail

TARGET="${1:-.}"
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
finding() { fail=1; printf '  ✗ %s\n' "$1"; }
section() { printf '\n== %s ==\n' "$1"; }

cd "$TARGET" || { echo "lint-app: cannot cd to $TARGET" >&2; exit 2; }

section "Blueprint syntax"
if command -v blueprint-compiler >/dev/null 2>&1; then
  found_blp=0; stale=0
  bpver=$(blueprint-compiler --version 2>&1 | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1)
  # blueprint-compiler < 0.16 predates syntax now common in GNOME apps; its failures are not app bugs
  old_bp=0; [ -n "$bpver" ] && [ "$(printf '%s\n0.16.0\n' "$bpver" | sort -V | head -1)" != "0.16.0" ] && old_bp=1
  while IFS= read -r blp; do
    found_blp=1
    if ! out=$(blueprint-compiler compile --output /dev/null "$blp" 2>&1); then
      if [ "$old_bp" = 1 ] || echo "$out" | grep -qE 'does not contain a type called|Namespace .* not found|Could not find'; then
        stale=$((stale + 1))   # toolchain predates the widget, not an app bug
      else
        finding "does not compile: $blp"
        echo "$out" | head -5 | sed 's/^/      /'
      fi
    fi
  done < <(find . -name '*.blp' -not -path '*/build/*' -not -path '*/_build/*')
  [ "$found_blp" = 0 ] && echo "  (no .blp files)"
  [ "$found_blp" = 1 ] && [ "$stale" = 0 ] && [ "$fail" = 0 ] && echo "  ok"
  [ "$stale" -gt 0 ] && echo "  note: $stale file(s) skipped: blueprint-compiler ${bpver:-?} or the installed libadwaita typelib is too old for the widgets used (see reference/blueprint.md)"
else
  echo "  (blueprint-compiler not installed — skipped)"
fi

section "GSettings schemas"
schemas=$(find . -name '*.gschema.xml' -not -path '*/build/*' -not -path '*/_build/*')
if [ -n "$schemas" ]; then
  schema_ok=1
  while IFS= read -r schema; do
    # key names must be kebab-case
    bad_keys=$(grep -oE 'name="[^"]*"' "$schema" | grep -E 'name="[^"]*[A-Z_][^"]*"' || true)
    if [ -n "$bad_keys" ]; then
      finding "$schema: non-kebab-case key(s): $(echo "$bad_keys" | tr '\n' ' ')"
      schema_ok=0
    fi
    if command -v glib-compile-schemas >/dev/null 2>&1; then
      dir=$(mktemp -d); cp "$schema" "$dir/"
      if ! glib-compile-schemas --strict --dry-run "$dir" >/dev/null 2>&1; then
        finding "$schema: fails glib-compile-schemas --strict"
        glib-compile-schemas --strict --dry-run "$dir" 2>&1 | head -5 | sed 's/^/      /'
        schema_ok=0
      fi
      rm -rf "$dir"
    fi
  done <<< "$schemas"
  [ "$schema_ok" = 1 ] && echo "  ok ($(echo "$schemas" | wc -l) schema(s))"
else
  echo "  (no .gschema.xml — apps that persist state should have one)"
fi

report_hits() { # $1=hits $2=advice $3=max-lines
  if [ -n "$1" ]; then
    fail=1
    echo "$1" | head -"${3:-10}" | sed 's/^/  ✗ /'
    echo "      → $2"
  else
    echo "  ok"
  fi
}

section "Deprecated widgets"
# name|snake_case prefix (empty = skip)|replacement. Versions: reference/versions.md, components/deprecated.md
deprecated_table='AdwFlap@adw_flap_@AdwOverlaySplitView
AdwLeaflet@adw_leaflet_@AdwNavigationView / AdwNavigationSplitView + AdwBreakpoint
AdwSqueezer@adw_squeezer_@AdwBreakpoint or AdwMultiLayoutView
AdwViewSwitcherTitle@adw_view_switcher_title_@AdwViewSwitcher + AdwViewSwitcherBar via breakpoint
AdwMessageDialog@adw_message_dialog_@AdwAlertDialog
AdwAboutWindow@adw_about_window_@AdwAboutDialog
AdwPreferencesWindow@adw_preferences_window_@AdwPreferencesDialog
AdwEnumListModel@adw_enum_list_model_@GtkEnumList (GTK 4.24)
GtkMessageDialog@gtk_message_dialog_@AdwAlertDialog
GtkAboutDialog@gtk_about_dialog_@AdwAboutDialog
GtkFileChooserDialog@gtk_file_chooser_dialog_@GtkFileDialog
GtkFileChooserNative@gtk_file_chooser_native_@GtkFileDialog
GtkColorChooserDialog@gtk_color_chooser_dialog_@GtkColorDialog
GtkFontChooserDialog@gtk_font_chooser_dialog_@GtkFontDialog
GtkShortcutsWindow@gtk_shortcuts_window_@AdwShortcutsDialog (libadwaita 1.8+)
GtkAssistant@gtk_assistant_@AdwNavigationView / AdwCarousel
GtkDialog@gtk_dialog_(new|run|add|get_content|set_default|response)@AdwDialog / AdwAlertDialog'
src_inc=(--include='*.blp' --include='*.ui' --include='*.py' --include='*.rs' --include='*.c' --include='*.h' --include='*.vala' --include='*.js' --include='*.ts' --include='*.xml' --include='*.css')
src_exc=(--exclude-dir=build --exclude-dir=_build --exclude-dir=target --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=po)
dep_found=0
while IFS='@' read -r name snake repl; do
  [ -z "$name" ] && continue
  short="${name#Adw}"; short="${short#Gtk}"; ns="Adw"; [[ "$name" == Gtk* ]] && ns="Gtk"
  # AdwFlap | Adw.Flap | adw::Flap | adw_flap_xxx
  re="\\b${name}\\b|\\b${ns}\\.${short}\\b|\\b${ns,,}::${short}\\b|\\b${snake}"
  hits=$(grep -rnE "$re" "${src_inc[@]}" "${src_exc[@]}" . 2>/dev/null | head -5 || true)
  if [ -n "$hits" ]; then
    dep_found=1; fail=1
    echo "$hits" | sed 's/^/  ✗ /'
    echo "      → $name is deprecated: use $repl"
  fi
done <<< "$deprecated_table"
if [ "$dep_found" = 0 ]; then echo "  ok"; fi

# Lowest libadwaita 1.x minor the app targets, or empty if undetectable. Sources, first hit wins:
# meson.build  dependency('libadwaita-1', version: '>= 1.N')   (the app's stated floor)
# Cargo.toml   libadwaita ... features = ["v1_N"]
# Flatpak      runtime-version "N" -> libadwaita (GNOME 44=1.3 45=1.4 46=1.5 47=1.6 48=1.7 49=1.8 50=1.9 51=1.10)
detect_adw_minor() {
  local v f
  v=$(grep -rhoE "libadwaita-1['\"]?[^)]*version: *['\"][><=! ]*1\.[0-9]+" --include=meson.build "${src_exc[@]}" . 2>/dev/null | grep -oE '1\.[0-9]+$' | cut -d. -f2 | sort -n | head -1)
  [ -z "$v" ] && v=$(grep -rhoE 'v1_[0-9]+' --include=Cargo.toml "${src_exc[@]}" . 2>/dev/null | cut -d_ -f2 | sort -n | tail -1)
  if [ -z "$v" ]; then
    f=$(grep -rlE '"finish-args"|^finish-args:' --include='*.json' --include='*.yml' --include='*.yaml' "${src_exc[@]}" . 2>/dev/null | head -1)
    if [ -n "$f" ]; then
      v=$(grep -hoE "[\"']?runtime-version[\"']?: *[\"']?[0-9]+" "$f" | grep -oE '[0-9]+' | head -1)
      [ -n "$v" ] && { [ "$v" -ge 44 ] 2>/dev/null && v=$((v - 41)) || v=; }   # GNOME 44..51 -> 3..10 (49=8, 50=9, 51=10)
    fi
  fi
  echo "$v"
}

section "Deprecated style classes and autoloaded CSS"
hits=$(grep -rnE '\.(large-title|app-notification)\b|"(large-title|app-notification)"|styles \[[^]]*"large-title"' "${src_inc[@]}" "${src_exc[@]}" . 2>/dev/null | head -15 || true)
report_hits "$hits" ".large-title → .title-1, .app-notification → AdwToast (tokens/style-classes.md)" 15
# .dim-label is only wrong where .dimmed exists (libadwaita 1.7+); older targets must keep it
dim_hits=$(grep -rnE '\.dim-label\b|"dim-label"|styles \[[^]]*"dim-label"' "${src_inc[@]}" "${src_exc[@]}" . 2>/dev/null | head -15 || true)
if [ -n "$dim_hits" ]; then
  adw_minor=$(detect_adw_minor)
  if [ -n "$adw_minor" ] && [ "$adw_minor" -ge 7 ]; then
    report_hits "$dim_hits" ".dim-label → .dimmed (app targets libadwaita 1.$adw_minor; .dimmed since 1.7, tokens/style-classes.md)" 15
  else
    fail_saved=$fail
    echo "$dim_hits" | sed 's/^/  ! /'
    if [ -n "$adw_minor" ]; then floor="1.$adw_minor (< 1.7)"; else floor="not detectable (no meson.build version, Cargo feature or Flatpak runtime-version)"; fi
    echo "      → warning: .dim-label is deprecated since libadwaita 1.7 (use .dimmed); not a finding because the app's libadwaita floor is $floor"
    fail=$fail_saved
  fi
else
  echo "  ok"
fi
hits=$(find . \( -name 'style-dark.css' -o -name 'style-hc.css' -o -name 'style-hc-dark.css' \) -not -path '*/build/*' -not -path '*/_build/*' -not -path './.git/*' 2>/dev/null || true)
report_hits "$hits" "autoloaded style-dark/hc CSS is deprecated in libadwaita 1.9: use one style.css with prefers-color-scheme / prefers-contrast media queries"

section "Window minimum size"
# Core apps (Files, Console, Loupe, Clocks, ...) request 360 wide; HIG adaptive.md: scale down to 360x294.
# Note only (a desktop-only app may have a reason): checks the first width-request within 12 lines of a window declaration.
wide=$(find . \( -name '*.blp' -o -name '*.ui' \) -not -path '*/build/*' -not -path '*/_build/*' -not -path './.git/*' -print0 2>/dev/null \
  | xargs -0 awk 'FNR==1{n=-1} /Adw\.ApplicationWindow|AdwApplicationWindow/{n=FNR} n>0 && FNR>=n && FNR<=n+12 && /width-request/ && !/height-request/ {v=$0; gsub(/[^0-9]/,"",v); if (v+0>360) print FILENAME ":" FNR ": width-request " v; n=-1}' 2>/dev/null || true)
if [ -n "$wide" ]; then
  echo "$wide" | sed 's/^/  ! /'
  echo "      → note: main window requests more than 360 px width; core GNOME apps stay at 360 and adapt with an AdwBreakpoint (reference/core-app-conventions.md)"
else
  echo "  ok"
fi

section "Native-ness (GNOME conventions)"
hits=$(grep -rnE 'gtk-application-prefer-dark-theme|(setenv|putenv|environ|set_var).*GTK_THEME' "${src_inc[@]}" "${src_exc[@]}" . 2>/dev/null | grep -v '^\./README' | head -5 || true)
report_hits "$hits" "do not force a theme; AdwApplication follows the system. Per-app override: AdwStyleManager.color-scheme" 5
hits=$(grep -rnE 'Gtk(\.|::)?StatusIcon|AppIndicator|appindicator|libayatana' "${src_inc[@]}" "${src_exc[@]}" . 2>/dev/null | head -5 || true)
report_hits "$hits" "GNOME has no system tray: use notifications + the Background portal (skills/portals-sandbox)" 5
hits=$(grep -rnE '"(xdg-open|notify-send)"|\bos\.system\(.xdg-open|Command::new\("(xdg-open|notify-send)"' "${src_inc[@]}" "${src_exc[@]}" . 2>/dev/null | head -5 || true)
report_hits "$hits" "use Gtk.UriLauncher / Gio.Notification (portals) instead of shelling out" 5
mapfile -t manifests < <(grep -rlE '"finish-args"|^finish-args:' --include='*.json' --include='*.yml' --include='*.yaml' "${src_exc[@]}" . 2>/dev/null | head -5 || true)
if [ "${#manifests[@]}" -gt 0 ]; then
  hits=$(grep -nE -e '--filesystem=(host|home)(:|"|$|[^-])' -e '--talk-name=org\.freedesktop\.Flatpak' -e '--socket=x11' "${manifests[@]}" 2>/dev/null | grep -vE 'fallback-x11' || true)
  report_hits "$hits" "broad Flatpak permissions: prefer portals; x11 only as fallback-x11 (skills/portals-sandbox)" 8
else
  echo "  (no Flatpak manifest found)"
fi
desktop=$(find . -name '*.desktop*' -not -path '*/build/*' -not -path './.git/*' | head -1)
meta=$(find . -name '*.metainfo.xml*' -o -name '*.appdata.xml*' | grep -v build | head -1)
[ -n "$desktop" ] || echo "  note: no .desktop file found (needed for launcher integration)"
[ -n "$meta" ] || echo "  note: no .metainfo.xml found (needed for GNOME Software / Flathub)"

section "Hardcoded colors in UI/CSS"
hits=$(grep -rnE '#[0-9a-fA-F]{6}\b|rgba?\(' --include='*.css' --include='*.blp' --include='*.ui' . 2>/dev/null | grep -v -e build/ -e '@' -e 'var(--' || true)
report_hits "$hits" "use CSS variables (var(--accent-bg-color), var(--error-color), …): tokens/colors.md"

section "Ellipsis"
# UI files: any '...' is wrong. Source files: only inside string literals.
hits=$(
  { grep -rn '\.\.\.' --include='*.blp' --include='*.ui' . 2>/dev/null
    grep -rnE '"[^"]*\.\.\.[^"]*"' --include='*.py' --include='*.rs' --include='*.c' --include='*.vala' --include='*.js' \
      --exclude-dir=tests --exclude-dir=test --exclude-dir=docs . 2>/dev/null
  } | grep -v -e build/ -e target/ || true)
report_hits "$hits" "use the … character, not three dots"

section "Untranslated tooltips in code-built UI"
hits=$(grep -rnE 'set_tooltip_text\s*\(\s*(Some\s*\(\s*)?"' --include='*.py' --include='*.rs' --include='*.c' --include='*.vala' --include='*.js' . 2>/dev/null | grep -v -e build/ -e target/ || true)
report_hits "$hits" 'wrap user-visible strings in gettext: _("…") / tr("…")' 15

section "Icon names"
icon_out=$(bash "$SPEC_DIR/scripts/check-icons.sh" .) || fail=1
echo "$icon_out" | sed 's/^/  /'

echo
if [ "$fail" = 0 ]; then
  echo "lint-app: clean. For the full 12-category audit read skills/hig-audit/SKILL.md"
else
  echo "lint-app: findings above. For the full 12-category audit read skills/hig-audit/SKILL.md"
fi
exit $fail
