#!/bin/bash
# lint-app.sh — quick HIG/infrastructure lint for a GTK4/libadwaita app.
# Runs the checks that are automatable; the rest need skills/hig-audit.
#
# Usage: scripts/lint-app.sh [options] [path-to-app-source]   (default: .)
#   --exclude PATTERN       skip a directory (repeatable). A pattern with a "/" is a path relative
#                           to the target (frontends/xfce), otherwise a directory name (vendor)
#   --manifest FILE         use this Flatpak manifest (permissions + libadwaita floor)
#   --flatpak-runtime N     GNOME runtime-version to derive the floor from (e.g. 50), no manifest needed
#   --adw-floor 1.N         state the libadwaita floor directly (wins over every other source)
#   --include-tests         also scan tests/, test/ (skipped by default: fixtures are not the app)
#   --no-default-excludes   scan everything (no tests, vendored trees, submodules, sibling frontends)
# Default scope: build dirs, tests/, vendored trees (vendor, third_party, subprojects), git
# submodules, and, when the target has a frontends/ directory, every frontends/* that does not
# use libadwaita (sibling toolkits in a monorepo) are not scanned. The Scope section says what was skipped.
# Exit:  0 = clean, 1 = findings
set -uo pipefail

# Newest stable libadwaita minor, assumed when the app declares no floor (reference/versions.md:
# GNOME 51 = libadwaita 1.10). Update with the "Current baseline" table.
NEWEST_ADW_MINOR=10

SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
finding() { fail=1; printf '  ✗ %s\n' "$1"; }
section() { printf '\n== %s ==\n' "$1"; }

user_excludes=(); opt_manifest=""; opt_runtime=""; opt_floor=""; include_tests=0; default_excludes=1; TARGET="."
while [ $# -gt 0 ]; do
  case "$1" in
    --exclude) user_excludes+=("${2:?--exclude needs a pattern}"); shift 2 ;;
    --manifest) opt_manifest="${2:?--manifest needs a file}"; shift 2 ;;
    --flatpak-runtime) opt_runtime="${2:?--flatpak-runtime needs a number}"; shift 2 ;;
    --adw-floor) opt_floor="${2:?--adw-floor needs 1.N}"; shift 2 ;;
    --include-tests) include_tests=1; shift ;;
    --no-default-excludes) default_excludes=0; shift ;;
    -h|--help) sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    --*) echo "lint-app: unknown option $1" >&2; exit 2 ;;
    *) TARGET="$1"; shift ;;
  esac
done
case "$opt_manifest" in /*|"") ;; *) opt_manifest="$(pwd)/$opt_manifest" ;; esac

cd "$TARGET" || { echo "lint-app: cannot cd to $TARGET" >&2; exit 2; }
[ -z "$opt_manifest" ] || [ -f "$opt_manifest" ] || { echo "lint-app: manifest $opt_manifest not found" >&2; exit 2; }

# ---- file list: every check reads from it, so exclusions apply everywhere ----
excl_names=(); excl_paths=(); skipped_notes=()
if [ "$default_excludes" = 1 ]; then
  excl_names+=(build _build builddir target .git .flatpak-builder node_modules po vendor third_party subprojects .venv venv __pycache__)
  [ "$include_tests" = 1 ] || excl_names+=(tests test testing)
  excl_paths+=(fisherman)
  if [ -f .gitmodules ]; then
    while IFS= read -r sm; do [ -n "$sm" ] && excl_paths+=("${sm#./}"); done < <(sed -n 's/^[[:space:]]*path[[:space:]]*=[[:space:]]*//p' .gitmodules)
  fi
  if [ -d frontends ]; then
    for d in frontends/*/; do
      d="${d%/}"; [ -d "$d" ] || continue
      if ! grep -rqE 'libadwaita|\bAdw[.A-Z:]|adw::|using Gtk 4' "$d" --include='*.blp' --include='*.ui' --include='*.py' --include='*.rs' --include='*.c' --include='*.vala' --include='*.js' --include='*.ts' --include='meson.build' --include='Cargo.toml' --exclude-dir=build --exclude-dir=_build --exclude-dir=.git --exclude-dir=target 2>/dev/null; then
        excl_paths+=("$d"); skipped_notes+=("$d (no libadwaita: another toolkit's frontend)")
      fi
    done
  fi
fi
for u in "${user_excludes[@]}"; do
  case "$u" in */*) excl_paths+=("${u#./}"); skipped_notes+=("$u (--exclude)") ;; *) excl_names+=("$u"); skipped_notes+=("$u/ (--exclude)") ;; esac
done
prune=()
for n in "${excl_names[@]}"; do prune+=(-name "$n" -o); done
for pth in "${excl_paths[@]}"; do prune+=(-path "./${pth%/}" -o); done
ALLF=$(mktemp); trap 'rm -f "$ALLF"' EXIT
find . \( "${prune[@]}" -false \) -prune -o -type f -print0 > "$ALLF" 2>/dev/null
# G <ext-regex> <grep args...>: grep (with file names) over the scanned files whose extension matches
G() { local ext=$1; shift; grep -zE "\.($ext)\$" "$ALLF" | xargs -0 -r grep -H "$@" 2>/dev/null; }
# files_re <regex>: scanned file names (one per line) matching a regex on the path
files_re() { tr '\0' '\n' < "$ALLF" | grep -E "$1" || true; }
# awk_files <path-regex> <awk args...>: run awk over the scanned files whose path matches
awk_files() { local re=$1; shift; files_re "$re" | tr '\n' '\0' | xargs -0 -r awk "$@"; }
SRC_EXT='blp|ui|py|rs|c|h|vala|js|ts|xml|css'
CODE_EXT='py|rs|c|h|vala|js|ts'

section "Scope"
echo "  scanning: $(pwd) ($(tr -cd '\0' < "$ALLF" | wc -c) files)"
if [ "$default_excludes" = 0 ]; then echo "  default exclusions off"
else
  [ "$include_tests" = 1 ] || echo "  skipped: tests/ and test/ directories (--include-tests to scan them)"
  [ -f .gitmodules ] && echo "  skipped: git submodules ($(sed -n 's/^[[:space:]]*path[[:space:]]*=[[:space:]]*//p' .gitmodules | tr '\n' ' '))"
fi
for n in "${skipped_notes[@]}"; do echo "  skipped: $n"; done

# ---- Flatpak manifest choice and libadwaita floor ----
# Manifests: files with finish-args. In a monorepo several exist (other toolkits, Devel variants), so
# prefer --manifest, then the one whose app-id matches this app's desktop/metainfo id, then the GNOME ones.
mapfile -t all_manifests < <(G 'json|ya?ml' -lE '"finish-args"|^finish-args:' | sort -u)
manifest_why=""; manifests=()
if [ -n "$opt_manifest" ]; then
  manifests=("$opt_manifest"); manifest_why="--manifest"
elif [ "${#all_manifests[@]}" -gt 0 ]; then
  app_ids=$({ files_re '\.desktop(\.in)?$' | sed 's|.*/||; s/\.in$//; s/\.desktop$//'
              files_re '\.(metainfo|appdata)\.xml(\.in)?$' | while IFS= read -r f; do sed -n 's|.*<id>\([^<]*\)</id>.*|\1|p' "$f" | head -1 | sed 's/\.desktop$//'; done
            } | grep -E '^[A-Za-z0-9_-]+(\.[A-Za-z0-9_-]+)+$' | sort -u)
  for m in "${all_manifests[@]}"; do
    mid=$(grep -hoE '"(app-)?id"[[:space:]]*:[[:space:]]*"[^"]+"|^(app-)?id:[[:space:]]*[^[:space:]]+' "$m" | head -1 | sed -E 's/^"?(app-)?id"?[[:space:]]*:[[:space:]]*//; s/"//g')
    if [ -n "$mid" ] && grep -qxF "$mid" <<< "$app_ids"; then manifests+=("$m"); manifest_why="app-id $mid matches the app's desktop/metainfo id"; fi
  done
  if [ "${#manifests[@]}" -eq 0 ]; then
    for m in "${all_manifests[@]}"; do grep -q 'org\.gnome\.Platform' "$m" && manifests+=("$m"); done
    [ "${#manifests[@]}" -gt 0 ] && manifest_why="GNOME-runtime manifests (no app-id match)"
  fi
  if [ "${#manifests[@]}" -eq 0 ] && [ "${#all_manifests[@]}" -eq 1 ]; then manifests=("${all_manifests[@]}"); manifest_why="only manifest"; fi
fi

# Floor sources, first hit wins: --adw-floor, meson.build dependency('libadwaita-1', version: '>= 1.N'),
# Cargo.toml features = ["v1_N"], --flatpak-runtime, the chosen GNOME manifest's runtime-version
# (GNOME 44=1.3 45=1.4 46=1.5 47=1.6 48=1.7 49=1.8 50=1.9 51=1.10), else the newest stable (assumed).
adw_minor=""; adw_src=""
runtime_to_minor() { [ "$1" -ge 44 ] 2>/dev/null && echo $(($1 - 41)); }
if [ -n "$opt_floor" ]; then
  adw_minor="${opt_floor#1.}"; adw_src="--adw-floor"
fi
if [ -z "$adw_minor" ]; then
  adw_minor=$(G 'build' -hoE "libadwaita-1['\"]?[^)]*version: *['\"][><=! ]*1\.[0-9]+" | grep -oE '1\.[0-9]+$' | cut -d. -f2 | sort -n | head -1)
  [ -n "$adw_minor" ] && adw_src="meson.build dependency('libadwaita-1') >= 1.$adw_minor"
fi
if [ -z "$adw_minor" ]; then
  adw_minor=$(G 'toml' -hoE 'v1_[0-9]+' | cut -d_ -f2 | sort -n | tail -1)
  [ -n "$adw_minor" ] && adw_src="Cargo.toml feature v1_$adw_minor"
fi
if [ -z "$adw_minor" ] && [ -n "$opt_runtime" ]; then
  adw_minor=$(runtime_to_minor "$opt_runtime"); [ -n "$adw_minor" ] && adw_src="--flatpak-runtime $opt_runtime (GNOME $opt_runtime)"
fi
if [ -z "$adw_minor" ] && [ "${#manifests[@]}" -gt 0 ]; then
  for m in "${manifests[@]}"; do
    grep -q 'org\.gnome\.Platform' "$m" || continue
    rv=$(grep -hoE "[\"']?runtime-version[\"']?: *[\"']?[0-9]+" "$m" | grep -oE '[0-9]+' | head -1)
    mm=$(runtime_to_minor "$rv")
    if [ -n "$mm" ] && { [ -z "$adw_minor" ] || [ "$mm" -lt "$adw_minor" ]; }; then adw_minor=$mm; adw_src="Flatpak runtime-version $rv in $m (GNOME runtime sets the floor)"; fi
  done
fi
adw_assumed=0
if [ -z "$adw_minor" ]; then
  adw_minor=$NEWEST_ADW_MINOR; adw_assumed=1
  adw_src="none declared (no meson.build version, Cargo feature or GNOME Flatpak runtime-version): assuming the newest stable, libadwaita 1.$NEWEST_ADW_MINOR (GNOME 51)"
fi

section "Libadwaita floor and Flatpak manifest"
echo "  floor: 1.$adw_minor — $adw_src"
[ "$adw_assumed" = 1 ] && echo "  note: floor ASSUMED, not declared; version-gated rules (.dim-label, AdwDialog) apply as for 1.$NEWEST_ADW_MINOR. Declare dependency('libadwaita-1', version: '>= 1.N') or pass --adw-floor / --flatpak-runtime"
if [ "${#all_manifests[@]}" -gt 1 ] || [ -n "$opt_manifest" ]; then
  echo "  note: ${#all_manifests[@]} Flatpak manifests in scope; using: ${manifests[*]:-none} (${manifest_why:-none chose})"
  [ "${#manifests[@]}" -eq 0 ] && echo "  note: none of them is a GNOME-runtime or app-id match; pass --manifest FILE to pick one"
elif [ "${#manifests[@]}" -eq 1 ]; then
  echo "  manifest: ${manifests[0]}"
else
  echo "  (no Flatpak manifest)"
fi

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
  done < <(files_re '\.blp$')
  [ "$found_blp" = 0 ] && echo "  (no .blp files)"
  [ "$found_blp" = 1 ] && [ "$stale" = 0 ] && [ "$fail" = 0 ] && echo "  ok"
  [ "$stale" -gt 0 ] && echo "  note: $stale file(s) skipped: blueprint-compiler ${bpver:-?} or the installed libadwaita typelib is too old for the widgets used (see reference/blueprint.md)"
else
  echo "  (blueprint-compiler not installed — skipped)"
fi

section "GSettings schemas"
schemas=$(files_re '\.gschema\.xml$')
if [ -n "$schemas" ]; then
  schema_ok=1
  while IFS= read -r schema; do
    # key names must be kebab-case
    bad_keys=$(grep -oE 'name="[^"]*"' "$schema" | grep -E 'name="[^"]*[A-Z_][^"]*"' || true)
    if [ -n "$bad_keys" ]; then
      finding "$schema: non-kebab-case key(s): $(echo "$bad_keys" | tr '\n' ' ')"
      schema_ok=0
    fi
    # a schema with no key, enum, flags or override defines nothing: dead file (or a stub to fill in)
    if ! grep -qE '<(key|enum|flags|override)[ >]' "$schema"; then
      finding "$schema: empty gschema (declares no keys): remove it, or add the settings it is for (skills/gsettings-backend)"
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
dep_found=0
while IFS='@' read -r name snake repl; do
  [ -z "$name" ] && continue
  short="${name#Adw}"; short="${short#Gtk}"; ns="Adw"; [[ "$name" == Gtk* ]] && ns="Gtk"
  # AdwFlap | Adw.Flap | adw::Flap | adw_flap_xxx
  re="\\b${name}\\b|\\b${ns}\\.${short}\\b|\\b${ns,,}::${short}\\b|\\b${snake}"
  hits=$(G "$SRC_EXT" -nE "$re" | head -5 || true)
  if [ -n "$hits" ]; then
    dep_found=1; fail=1
    echo "$hits" | sed 's/^/  ✗ /'
    echo "      → $name is deprecated: use $repl"
  fi
done <<< "$deprecated_table"
if [ "$dep_found" = 0 ]; then echo "  ok"; fi

section "Modal windows used as dialogs (AdwDialog)"
# Adw.Window / Gtk.Window that is modal or has a transient-for parent is a dialog in all but name. AdwDialog (libadwaita 1.5)
# adds the bottom-sheet adaptivity, Esc to close and focus trap. Parentless top-level windows (a gate/splash window) are fine.
dlg_hits=$(
  { awk_files '\.blp$' '
      /(Adw|Gtk)\.Window[[:space:]]*[A-Za-z_]*[[:space:]]*\{|:[[:space:]]*(Adw|Gtk)\.Window[[:space:]]*\{/ && !/ApplicationWindow/ {n=FNR; decl=$0; file=FILENAME}
      n>0 && FILENAME==file && FNR<=n+15 && /modal:[[:space:]]*true|transient-for:/ {sub(/^[[:space:]]+/,"",decl); m=$0; sub(/^[[:space:]]+/,"",m); print FILENAME ":" n ": " decl " " m; n=0}
      FNR==1 {n=0}' | sed 's/[[:space:]]\{2,\}/ /g'
    awk_files '\.ui$' '
      /<template class="[^"]*" parent="(AdwWindow|GtkWindow)"|<object class="(AdwWindow|GtkWindow)"/ {n=FNR; decl=$0; file=FILENAME}
      n>0 && FILENAME==file && FNR<=n+15 && /name="(modal|transient-for)"/ && !/>(False|0|false)</ {sub(/^[[:space:]]+/,"",decl); print FILENAME ":" n ": " decl; n=0}
      FNR==1 {n=0}'
    # Python / JS / Vala / Rust: a window subclass or instance with modal=True / set_modal(True) / transient_for in the same file
    files_re '\.(py|js|ts|vala|rs)$' | while IFS= read -r f; do
      if grep -qE 'set_modal\((True|true)\)|modal[[:space:]]*[=:][[:space:]]*(True|true)|set_transient_for|transient_for[[:space:]]*=|transient-for' "$f"; then
        grep -nE 'class [A-Za-z_]+\((Adw|Gtk)\.Window[,)]|(Adw|Gtk)\.Window\(|extends (Adw|Gtk)\.Window|adw::Window|\bAdw\.Window\b' "$f" | grep -v ApplicationWindow | sed "s|^|$f:|" | head -3
      fi
    done
  } | sort -u || true)
if [ -n "$dlg_hits" ]; then
  if [ "$adw_minor" -ge 5 ]; then
    report_hits "$dlg_hits" "modal/transient Adw.Window or Gtk.Window used as a dialog: use AdwDialog (or AdwAlertDialog for a short question), present(parent). Needs libadwaita 1.5; the app targets 1.$adw_minor$([ "$adw_assumed" = 1 ] && echo ' (assumed)'). components/dialog.md" 15
  else
    echo "$dlg_hits" | head -15 | sed 's/^/  ! /'
    echo "      → warning: dialog-like windows; AdwDialog needs libadwaita 1.5 and the app's floor is 1.$adw_minor, so not a finding"
  fi
else
  echo "  ok"
fi

section "Structure smells"
# ScrolledWindow directly around AdwPreferencesPage: the page scrolls itself, so this nests two scrollers
sw_hits=$(awk_files '\.(blp|ui|py|js|ts|vala|rs)$' '
    FNR==1 {n=0}
    /ScrolledWindow/ && !/^[[:space:]]*(#|\/\/)/ {n=FNR; where=$0}
    n>0 && FNR>n && FNR<=n+8 && /PreferencesPage[^A-Za-z_]|PreferencesPage$/ && !/^[[:space:]]*(#|\/\/)/ {sub(/^[[:space:]]+/,"",where); print FILENAME ":" n ": " where " > ... PreferencesPage (line " FNR ")"; n=0}' || true)
report_hits "$sw_hits" "AdwPreferencesPage already scrolls: drop the ScrolledWindow (components/preferences-page.md, reference/anti-patterns.md)" 15
# Hidden duplicate relays (heuristic, note only): the same id declared as an always-hidden Button in several files
relay=$(awk_files '\.(blp|ui)$' '
    FNR==1 {n=0}
    /^[[:space:]]*(\[[a-z]+\][[:space:]]*)?(Gtk\.)?Button [A-Za-z_][A-Za-z0-9_]*[[:space:]]*\{/ {n=FNR; id=$0; sub(/^.*Button /,"",id); sub(/[[:space:]]*\{.*/,"",id)}
    /<object class="GtkButton" id="[^"]+"/ {n=FNR; id=$0; sub(/^.*id="/,"",id); sub(/".*/,"",id)}
    n>0 && FNR<=n+6 && (/visible:[[:space:]]*false/ || /name="visible">(False|false|0)</) {print id "\t" FILENAME ":" FNR; n=0}' \
  | sort | awk -F'\t' '{c[$1]++; w[$1]=w[$1] " " $2} END {for (i in c) if (c[i]>=3) print i " is an always-hidden Button in " c[i] " files:" w[i]}' || true)
if [ -n "$relay" ]; then
  echo "$relay" | head -5 | sed 's/^/  ! /'
  echo "      → note (heuristic): hidden duplicate buttons mirrored by code are a relay; keep the one visible action in the header/page and expose a signal or property instead (skills/wizard-assistant). Not a finding"
else
  echo "  ok"
fi

section "Deprecated style classes and autoloaded CSS"
hits=$(G "$SRC_EXT" -nE '\.(large-title|app-notification)\b|"(large-title|app-notification)"|styles \[[^]]*"large-title"' | head -15 || true)
report_hits "$hits" ".large-title → .title-1, .app-notification → AdwToast (tokens/style-classes.md)" 15
# .dim-label is only wrong where .dimmed exists (libadwaita 1.7+); older targets must keep it
dim_hits=$(G "$SRC_EXT" -nE '\.dim-label\b|"dim-label"|styles \[[^]]*"dim-label"' | head -15 || true)
if [ -n "$dim_hits" ]; then
  if [ "$adw_minor" -ge 7 ]; then
    report_hits "$dim_hits" ".dim-label → .dimmed (app targets libadwaita 1.$adw_minor$([ "$adw_assumed" = 1 ] && echo ', assumed: see floor above'); .dimmed since 1.7, tokens/style-classes.md)" 15
  else
    fail_saved=$fail
    echo "$dim_hits" | sed 's/^/  ! /'
    echo "      → warning: .dim-label is deprecated since libadwaita 1.7 (use .dimmed); not a finding because the app's libadwaita floor is 1.$adw_minor (< 1.7)"
    fail=$fail_saved
  fi
else
  echo "  ok"
fi
hits=$(files_re '(^|/)style-(dark|hc|hc-dark)\.css$')
report_hits "$hits" "autoloaded style-dark/hc CSS is deprecated in libadwaita 1.9: use one style.css with prefers-color-scheme / prefers-contrast media queries"

section "Window minimum size"
# Core apps (Files, Console, Loupe, Clocks, ...) request 360 wide; HIG adaptive.md: scale down to 360x294.
# Note only (a desktop-only app may have a reason): checks the first width-request within 12 lines of a window declaration.
wide=$(files_re '\.(blp|ui)$' | tr '\n' '\0' \
  | xargs -0 -r awk 'FNR==1{n=-1} /Adw\.ApplicationWindow|AdwApplicationWindow/{n=FNR} n>0 && FNR>=n && FNR<=n+12 && /width-request/ && !/height-request/ {v=$0; gsub(/[^0-9]/,"",v); if (v+0>360) print FILENAME ":" FNR ": width-request " v; n=-1}' 2>/dev/null || true)
if [ -n "$wide" ]; then
  echo "$wide" | sed 's/^/  ! /'
  echo "      → note: main window requests more than 360 px width; core GNOME apps stay at 360 and adapt with an AdwBreakpoint (reference/core-app-conventions.md)"
else
  echo "  ok"
fi

section "Native-ness (GNOME conventions)"
hits=$(G "$SRC_EXT" -nE 'gtk-application-prefer-dark-theme|(setenv|putenv|environ|set_var).*GTK_THEME' | grep -v '^\./README' | head -5 || true)
report_hits "$hits" "do not force a theme; AdwApplication follows the system. Per-app override: AdwStyleManager.color-scheme" 5
hits=$(G "$SRC_EXT" -nE 'Gtk(\.|::)?StatusIcon|AppIndicator|appindicator|libayatana' | head -5 || true)
report_hits "$hits" "GNOME has no system tray: use notifications + the Background portal (skills/portals-sandbox)" 5
hits=$(G "$SRC_EXT" -nE '"(xdg-open|notify-send)"|\bos\.system\(.xdg-open|Command::new\("(xdg-open|notify-send)"' | head -5 || true)
report_hits "$hits" "use Gtk.UriLauncher / Gio.Notification (portals) instead of shelling out" 5
if [ "${#manifests[@]}" -gt 0 ]; then
  hits=$(grep -nHE -e '--filesystem=(host|home)(:|"|$|[^-])' -e '--talk-name=org\.freedesktop\.Flatpak' -e '--socket=x11' "${manifests[@]}" 2>/dev/null | grep -vE 'fallback-x11' || true)
  report_hits "$hits" "broad Flatpak permissions: prefer portals; x11 only as fallback-x11 (skills/portals-sandbox)" 8
else
  echo "  (no Flatpak manifest found)"
fi
desktop=$(files_re '\.desktop(\.in)?$' | head -1)
meta=$(files_re '\.(metainfo|appdata)\.xml(\.in)?$' | head -1)
[ -n "$desktop" ] || echo "  note: no .desktop file found (needed for launcher integration)"
[ -n "$meta" ] || echo "  note: no .metainfo.xml found (needed for GNOME Software / Flathub)"

section "Hardcoded colors in UI/CSS"
hits=$(G 'css|blp|ui' -nE '#[0-9a-fA-F]{6}\b|rgba?\(' | grep -v -e '@' -e 'var(--' || true)
report_hits "$hits" "use CSS variables (var(--accent-bg-color), var(--error-color), …): tokens/colors.md"
# CSS written as strings in code (Gtk.CssProvider.load_from_string, GString, template literals). Comment lines and var(--) lines are skipped.
hits=$(G "$CODE_EXT" -nE "([:[:space:]\"'(,]#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?\b|(^|[^A-Za-z_.])rgba?\()" \
  | grep -vE -e '^[^:]*:[0-9]+:[[:space:]]*(#|//|\*|/\*)' -e 'var\(--' || true)
report_hits "$hits" "hex/rgb() inside a CSS string in code: use CSS variables (tokens/colors.md). Intentional fixed colours (a QR code's white quiet zone) are fine: say so in the audit" 10
# @name colours still work but var(--name) is the current spelling (libadwaita 1.0 named colours, kept for compatibility)
hits=$(G 'css|blp|ui|py|js|ts|rs|c|vala' -nE '(^|[^[:alnum:]_@-])@[a-z]+(_[a-z]+)*_color\b' | grep -v '@define-color' | head -5 || true)
if [ -n "$hits" ]; then
  echo "$hits" | sed 's/^/  ! /'
  echo "      → note: @named_color is the older spelling; prefer var(--accent-color) etc. (tokens/colors.md). Not a finding"
fi

section "Ellipsis"
# Only strings that reach the UI count: blueprint/.ui strings, and in code a string passed to _()/N_()/gettext()/tr()
# or to a label/title/tooltip/... setter or keyword. Comments, docstrings and log/print/raise lines are not UI.
code_comment='^[^:]*:[0-9]+:[[:space:]]*(#|//|\*|/\*|""")'
code_log='(log|logger|logging|LOG)[A-Za-z_]*\.(debug|info|warning|warn|error|exception|critical)\(|\bprint\(|println!|eprintln!|\bg_(debug|message|warning|critical|printerr)\(|\b(debug|info|warn|error|trace)!\(|console\.(log|warn|error)|\braise |Exception\('
code_ui='\b(_|N_|C_|gettext|ngettext|pgettext|tr)!?\(|set_(label|title|subtitle|text|tooltip_text|tooltip_markup|placeholder_text|heading|body|description|markup|detail)\(|\b(label|title|subtitle|tooltip_text|placeholder_text|heading|body|description|text|markup)[[:space:]]*[=:][^=]'
hits=$(
  { G 'blp' -nE '"[^"]*\.\.\.[^"]*"' | grep -vE '^[^:]*:[0-9]+:[[:space:]]*//'
    G 'ui' -nE '<property name="(label|title|subtitle|tooltip-text|placeholder-text|text|heading|body|description)"[^>]*>[^<]*\.\.\.'
    G "$CODE_EXT" -nE "[\"'][^\"']*\.\.\.[^\"']*[\"']" | grep -vE -e "$code_comment" -e "$code_log" | grep -E "$code_ui"
  } || true)
report_hits "$hits" "use the … character, not three dots. Only items that need more input open with an ellipsis (Save As…); an item that acts at once (Continue, Power Off) has none"

section "Untranslated tooltips in code-built UI"
hits=$(G "$CODE_EXT" -nE 'set_tooltip_text\s*\(\s*(Some\s*\(\s*)?"' || true)
report_hits "$hits" 'wrap user-visible strings in gettext: _("…") / tr("…")' 15

section "Icon names"
icon_args=(); [ "$include_tests" = 1 ] && icon_args+=(--include-tests)
[ "$default_excludes" = 0 ] && icon_args+=(--no-default-excludes)
for n in "${excl_names[@]}"; do icon_args+=(--exclude "$n"); done
for n in "${excl_paths[@]}"; do icon_args+=(--exclude "$n"); done
icon_out=$(bash "$SPEC_DIR/scripts/check-icons.sh" "${icon_args[@]}" .) || fail=1
echo "$icon_out" | sed 's/^/  /'

echo
if [ "$fail" = 0 ]; then
  echo "lint-app: clean. For the full 12-category audit read skills/hig-audit/SKILL.md"
else
  echo "lint-app: findings above. For the full 12-category audit read skills/hig-audit/SKILL.md"
fi
exit $fail
