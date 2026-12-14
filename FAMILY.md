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
| [kde-gui-spec](https://github.com/hanthor/kde-gui-spec) | KDE Plasma, Qt6 + Kirigami | published |
| [dux-gui-spec](https://github.com/hanthor/dux-gui-spec) | Dux Shell (formerly DankMaterialShell) on niri, Quickshell QML | published |
| [pantheon-gui-spec](https://github.com/hanthor/pantheon-gui-spec) | elementary OS Pantheon, GTK4 + Granite | published |
| [cosmic-gui-spec](https://github.com/hanthor/cosmic-gui-spec) | COSMIC, libcosmic + iced | published |
| [xfce-gui-spec](https://github.com/hanthor/xfce-gui-spec) | Xfce, GTK3 + libxfce4ui | published |

Each sibling follows the shared layout above and is younger than this repo, so expect
fewer audits. If a task falls outside what a sibling covers, fall back to the platform's
own docs.
