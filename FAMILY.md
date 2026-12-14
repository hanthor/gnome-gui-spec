# The desktop-spec family

`gnome-gui-spec` is the reference implementation of an agent-first GUI spec per
desktop: an agent can **build** a native-feeling app, **audit** an existing app, and
**fix** violations, by reading a small router (`SKILL.md`) and then only the one or
two files its task needs.

All specs share one layout: `README.md`, `SKILL.md` (router), `AGENTS.md`, `ONBOARD.md`,
`QUICKSTART.md`, `INDEX.md`, `package.json`, `tokens/`, `components/`, `skills/` (including a
platform-specific *native-ness* skill), `reference/`, `audits/` (with `TEMPLATE.md`),
`scripts/` (lint + `counts.sh`), `.github/workflows/ci.yml`.

| Spec | Desktop / toolkit | Status |
|------|-------------------|--------|
| [gnome-gui-spec](https://github.com/hanthor/gnome-gui-spec) | GNOME, GTK4 + libadwaita | published (this repo) |
| kde-gui-spec | KDE Plasma, Qt + Kirigami | planned, not yet published |
| niri-shell-gui-spec | Niri-based shells | planned, not yet published |
| pantheon-gui-spec | elementary OS Pantheon | planned, not yet published |
| cosmic-gui-spec | COSMIC | planned, not yet published |
| xfce-gui-spec | Xfce, GTK | planned, not yet published |

Each planned entry becomes a link when its repository is published. Until then do not
assume the repositories exist; if one is missing, use the platform's own docs.
