# Design Tokens: Spacing

## Spacing Scale
Values extracted from 12 GNOME Core apps. Re-measured 2026-12 on ten current core apps ([core-app-conventions.md](../reference/core-app-conventions.md)): 12 is the dominant margin (7 apps), 6 the inner spacing, 18 grid/popover/outer, 24 section gap; off-scale 3/4/8/9/10/14/16/26/32 also occur, so treat the scale as the default, not a hard rule.

| Value | Where | Priority |
|-------|-------|----------|
| `0` | Eliminating margins (welcome full-bleed) | Rare |
| `3` | Tight icon+label, toggle buttons | Rare |
| `4` | Inline progress, compact badges | Rare |
| `6` | **Row spacing** — icon↔label, list items, title↔subtitle | **Primary** |
| `8` | Horizontal layout, card gaps | Common |
| `10` | Inter-group spacing, list row internal | Frequent |
| `12` | **Container interior** — default padding | **Primary** |
| `16` | Card interior (non-standard, Tavern) | Avoid |
| `18` | **Card/grid interior** — generous padding | **Primary** |
| `20` | Content boxes (non-standard, Tavern) | Avoid |
| `24` | **Section margin** — between major groups | **Primary** |
| `32` | Bottom page padding | Occasional |
| `36` | Image↔heading gap in carousel/tour | Occasional |
| `40` | Bottom page padding | Occasional |
| `48` | Carousel bottom (offset from dots) | Occasional |

## Standard Row Padding
```
margin-top: 12;
margin-bottom: 12;
margin-start: 12;
margin-end: 12;
```

## Standard Card/Grid Padding
```
margin-top: 18;
margin-bottom: 18;
margin-start: 18;
margin-end: 18;
```

## Container Spacing
```
Box { spacing: 12; }    /* default container */
Box { spacing: 6; }     /* tight controls */
Box { spacing: 18; }    /* card layout */
Box { spacing: 24; }    /* section-level */
```

## FlowBox / Grid
```
column-spacing: 8;
row-spacing: 8;
```
