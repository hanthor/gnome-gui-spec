# Design Tokens: Window Sizing, Sidebars, Breakpoints

Values extracted from 34 GNOME app audits (older revisions) plus a 2026-12 re-measurement of ten core apps; where they disagree the core-app number wins. Evidence and confidence: [reference/core-app-conventions.md](../reference/core-app-conventions.md).

## Window Sizing

| Property | Typical Value | Notes |
|----------|--------------|-------|
| `width-request` | `360` | **Minimum width** — universal |
| `height-request` | `294` (HIG: 360x294; Files, Console, Loupe, Clocks); `260`, `300` in older audits | Minimum height. Core outliers: Contacts 240, Software 400, Calendar 600, Calculator 616 |
| `default-width` x `default-height` | core apps: 600x498 Loupe, 700x520 Text Editor, 800x600 Calendar/Contacts, 870x690 Clocks, 890x550 Files, 980x640 Settings, 1200x800 Software | Content-dependent, no norm |
| `content-width` (prefs) | `462`, `520`, `600`, `610`, `640` | Preferences dialog |

## Sidebar Widths

| Property | Value | App |
|----------|-------|-----|
| `min-sidebar-width` | `255`–`280` | Property sidebars |
| `min-sidebar-width` | `300` | Manuals sidebar |
| `min-sidebar-width` / `max` / fraction | libadwaita defaults `180` / `280` / `0.25`: left unset by Settings, Files (fraction 0.2), Calendar | Do not override unless you need to |
| `min-sidebar-width` `260`, `max` `360`, fraction `0.3` | Contacts | Content-heavy list rows |
| Text Editor properties panel | `width-request: 300` in a revealer (not a split view) | measured 2026-12 |
| `sidebar-width-fraction` | `0.5` | D-Spy navigation split (50%) |
| `sidebar-width-fraction` | `0.66` | D-Spy overlay split (66%) |
| `max-sidebar-width` | `400` | D-Spy navigation split |
| `max-sidebar-width` | `800` | D-Spy overlay split |

## Breakpoint Values

| Condition | App | Effect |
|-----------|-----|--------|
| `max-width: 500sp` | Text Editor (measured 2026-12), D-Spy | Layout switches to narrow (`AdwMultiLayoutView`) / nested split view collapses |
| `max-width: 550sp` | Settings (measured 2026-12), Software | Split view collapses; ViewSwitcher→bottom ViewSwitcherBar |
| `max-width: 560sp` | Builder, Contacts | Sidebar collapses |
| `max-width: 590sp` | Loupe | Layout switches to narrow |
| `max-width: 600sp` | Clocks, Manuals | Reveal ViewSwitcherBar; full layout swap wide→narrow via MultiLayoutView |
| `max-width: 700sp` | D-Spy | Outer OverlaySplitView collapses to overlay mode |
| `min-width: 590sp` | Loupe | Layout switches to wide |

Other measured breakpoints: Files `682sp`, Calendar `1000sp` then `700sp`, Console `400px`, Calculator `699px`. The recurring band is 550-600sp.
