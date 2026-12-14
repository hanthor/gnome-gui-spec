# GNOME Agent Library — Full Index

> Agents: start at [SKILL.md](SKILL.md) (the router) and read only what it
> points to. This index is the complete human-browsable catalog.

## Master Reference
- **[GNOME-AGENT-GUIDE.md](GNOME-AGENT-GUIDE.md)** — Complete 12-section specification (HIG snapshot + 34 app audits; platform baseline in [reference/versions.md](reference/versions.md))
- **[COMPONENT-LIBRARY.md](COMPONENT-LIBRARY.md)** — component catalog (47 files) with Blueprint/XML examples
- **[INTENT-MAP.md](INTENT-MAP.md)** — Intent → pattern → code example lookup (34 audited apps)

## Onboarding & Quickstart
- **[ONBOARD.md](ONBOARD.md)** — point any agent at this file; it installs and learns the library itself
- **[QUICKSTART.md](QUICKSTART.md)** — zero → app → Flatpak, with lanes for Python, Rust, C, GJS

## Skills (25)

### Workflow
| Folder | What it does |
|--------|--------------|
| [quick-start](skills/quick-start/SKILL.md) | Minimal compliant GNOME app from scratch |
| [language-quickstart](skills/language-quickstart/SKILL.md) | Build setup: Python, Rust, C, Vala, GJS + Flatpak |
| [hig-audit](skills/hig-audit/SKILL.md) | 12-category HIG compliance audit → fix loop |
| [flatpak-packaging](skills/flatpak-packaging/SKILL.md) | Flatpak manifest, sandbox permissions, Flathub submission |
| [github-actions-ci](skills/github-actions-ci/SKILL.md) | CI, Flatpak release automation, Xvfb GUI smoke tests |
| [native-ness](skills/native-ness/SKILL.md) | What makes an app feel native on GNOME vs a port; fixes per tell |
| [look-and-feel](skills/look-and-feel/SKILL.md) | Match the core apps' measured house style; checklist |
| [portals-sandbox](skills/portals-sandbox/SKILL.md) | XDG portals via GTK/GLib APIs, minimal Flatpak finish-args, sandbox debugging |

### Patterns
| Folder | What it teaches |
|--------|-----------------|
| [preferences-dialog](skills/preferences-dialog/SKILL.md) | Preferences dialog + Ctrl+comma + GSettings |
| [gsettings-backend](skills/gsettings-backend/SKILL.md) | GSettings schema, binding, window state |
| [delete-with-undo](skills/delete-with-undo/SKILL.md) | 4-tier destructive action system + undo toasts |
| [view-switcher](skills/view-switcher/SKILL.md) | Flat page switching with 3-5 tabs |
| [tabbed-documents](skills/tabbed-documents/SKILL.md) | AdwTabView multi-document support |
| [sidebar-navigation](skills/sidebar-navigation/SKILL.md) | OverlaySplitView, NavigationSplitView |
| [adaptive-layout](skills/adaptive-layout/SKILL.md) | Breakpoints, responsive design, BottomSheet |
| [header-bar](skills/header-bar/SKILL.md) | Header bar layout, buttons, tooltips |
| [empty-state](skills/empty-state/SKILL.md) | Loading spinners, empty states, StatusPages |
| [toast-feedback](skills/toast-feedback/SKILL.md) | Toasts, undo buttons, banners vs dialogs |
| [search-pattern](skills/search-pattern/SKILL.md) | SearchBar, live filtering, no-results state |
| [radio-group](skills/radio-group/SKILL.md) | CheckButton radio groups in preferences |
| [wizard-assistant](skills/wizard-assistant/SKILL.md) | Sequential setup flow, Back/Forward nav |
| [carousel-tour](skills/carousel-tour/SKILL.md) | AdwCarousel onboarding with nav dots |
| [shortcuts-window](skills/shortcuts-window/SKILL.md) | Shortcuts help window + standard accelerators |
| [about-dialog](skills/about-dialog/SKILL.md) | AdwAboutDialog + AppStream metainfo |
| [accessibility](skills/accessibility/SKILL.md) | A11y labels, roles, keyboard nav, Orca testing |

## Scripts
| Script | What it checks |
|--------|----------------|
| [scripts/lint-app.sh](scripts/lint-app.sh) | Blueprint syntax, schemas (incl. empty ones), deprecated widgets + style classes, modal windows that should be `AdwDialog`, `ScrolledWindow` around `AdwPreferencesPage`, native-ness smells, hardcoded colors (also in CSS strings in code), ellipsis in UI strings, icons. Monorepo aware: `--exclude`, `--manifest`, `--flatpak-runtime`, `--adw-floor`; states the libadwaita floor it used (assumes the newest stable if none is declared). Regression test: [scripts/test-lint.sh](scripts/test-lint.sh) |
| [scripts/check-icons.sh](scripts/check-icons.sh) | Every `-symbolic` icon name against the 586-icon Adwaita catalog, with suggestions |
| [scripts/counts.sh](scripts/counts.sh) | Single source of truth for counts quoted in docs; `--check` fails CI on drift |
| [scripts/validate.py](scripts/validate.py) | Skill frontmatter, internal links/anchors, path references |
| [scripts/verify-citations.py](scripts/verify-citations.py) | Re-check an audit's file:line citations against a fresh clone |

## Components (47 files)
One file per widget with Blueprint + XML + code examples in
[components/](components/), indexed by category in
[COMPONENT-LIBRARY.md](COMPONENT-LIBRARY.md).

## Design Tokens
| File | Contents |
|------|----------|
| [tokens/spacing.md](tokens/spacing.md) | Margin, padding, spacing scale |
| [tokens/sizing.md](tokens/sizing.md) | Window sizing, sidebar widths, breakpoints |
| [tokens/typography.md](tokens/typography.md) | Font classes, capitalization rules |
| [tokens/style-classes.md](tokens/style-classes.md) | CSS class reference, deprecations, compound patterns |
| [tokens/colors.md](tokens/colors.md) | Accent colors, named colors as CSS variables |
| [tokens/icons.md](tokens/icons.md) | Symbolic icon reference by category |

## Reference
- [reference/app-architecture.md](reference/app-architecture.md) — window structure, navigation choice, adaptive strategy, project layout
- [reference/app-templates.md](reference/app-templates.md) · [reference/layout-recipes.md](reference/layout-recipes.md) — skeleton widget trees
- [reference/anti-patterns.md](reference/anti-patterns.md) — anti-patterns + build checklist
- [reference/versions.md](reference/versions.md) — GNOME 51 / libadwaita 1.10 baseline, since-versions, deprecations
- [reference/core-app-conventions.md](reference/core-app-conventions.md) — measured house style of ten core apps + HIG-vs-practice table; per-app pages in [reference/core-apps/](reference/core-apps/)
- [reference/open-questions.md](reference/open-questions.md) — resolved / still-unknown verification items
- [reference/blueprint.md](reference/blueprint.md) — blueprint-compiler changes
- [reference/hig/](reference/hig/) — all **47 GNOME HIG pages** as markdown
- [reference/icons.md](reference/icons.md) — **586 Adwaita symbolic icons**

## App Audits (34)
Pattern-harvest audits of GNOME Core apps + dev tools in [audits/](audits/).
Template for new audits: [audits/TEMPLATE.md](audits/TEMPLATE.md).
Compliance-audit framework: [audits/audit-framework.md](audits/audit-framework.md).
