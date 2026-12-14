# Calculator (org.gnome.Calculator) core-app facts
> Measured from https://gitlab.gnome.org/GNOME/gnome-calculator.git @ ddc4b79, 2026-12-14. Vala + Blueprint (.blp); CSS src/ui/style.css. Paths repo-relative.

## 1. Window
- `height-request: 616` (`src/ui/math-window.blp:119`); no width-request on window. GSettings `window-size` default (-1,-1) (`data/org.gnome.calculator.gschema.xml:131-132`).
- Default width is set per mode in code: Basic 360sp, Advanced/Financial/Programming/Keyboard 700sp (`src/math-window.vala:141,147,153,159,165`).
- Button panels are `Adw.BreakpointBin` with `width-request: 360` and breakpoint `max-width: 699px` -> `multi_layout_view.layout-name: "carousel"` (`src/ui/buttons-advanced.blp:5-12`, same in financial/programming). Advanced panel `height-request: 260` (`:6`).

## 2. Structure
- Adw.ApplicationWindow > Adw.ToolbarView (`top-bar-style: raised`) > [top] HeaderBar; content Adw.Clamp (`maximum-size`/`tightening-threshold` 700, `unit: px`) > vertical Box: display card box (HistoryView + MathDisplay), MathConverter (card), MathButtons (`math-window.blp:117-210`).
- Header: title = MenuButton "Mode Selection" (`always-show-arrow`, label = current mode); start: undo, redo, back (go-previous, tooltip "Financial"); end: primary menu (`:125-162`).
- Mode menu: _Basic, _Advanced, _Financial, _Programming, _Keyboard, _Conversion (`:7-37`).

## 3. Sidebar/navigation
No sidebar. Mode switching is a menu in the title; narrow layout uses an Adw.Carousel of button pages (`buttons-advanced.blp:36-41`).

## 4. Spacing
| Value | Where |
|---|---|
| 700px | 10 x 64px buttons + 9 x 4px spacing + 2 x 12px margin (comment `math-window.blp:166`) |
| 4px | button grid `border-spacing` (`style.css:197-198`) |
| 12px | `.display-container` margin 12 12 0 12 (`style.css:3-4`), last-child bottom 12; `box.math-buttons` margin (`:204-205`); carousel buttons margin 12 12 0 12 (`:209-210`) |
| 6px | history entry padding `6px 3px` (`style.css:54-57`); bit-panel `12px 6px 0` |
- Button size: min 64px wide x 44px high, 5 columns/rows (`style.css:186-191`); small layout zeroes display margins and radius (`clamp > .small .display-container`, `style.css:16-26`). MathDisplay min-height 52px; converter padding `12px 12px 0 12px`.

## 5. Typography & style classes
- Cards: display and converter use `.card` + `.display-container` (`math-window.blp:180-182,197-199`).
- Buttons: `.number-button` and `.clear-button` 1.2em/bolder, function buttons 1.1em, `.suggested-action` (equals) 1.6em (`style.css:215-245`); history entries 1.3em with `tnum` font feature, answers bold; source view 1.4em (`style.css:110`).
- Custom classes: `math-buttons`, `buttons`, `function-button`, `numeric-point-button`, `history-view`, `history-entry`. No title-N/heading/dimmed use in main UI.

## 6. Icons
edit-undo-symbolic, edit-redo-symbolic, go-previous-symbolic, open-menu-symbolic, edit-find-symbolic (currency search empty page). Buttons use text labels/glyphs, not icons.

## 7. Preferences/dialogs/menus
- Adw.PreferencesDialog, 1 page, 2 groups: "General" (SpinRow Number of _Decimals, SwitchRow Trailing _Zeroes, SwitchRow _Group Digits, ComboRow _Angle Units, ComboRow _Word Size), "Currency Conversion" (ComboRow refresh interval, ComboRow _Currency Display) (`math-preferences.blp:43-90`). Plus a nav subpage "Favorite Currencies" (`:10`).
- Primary menu (`math-window.blp:43-113`): _New Window | _Clear History (hidden when disabled) | Result Format radio section (_Automatic, _Fixed, _Scientific, _Engineering) | _Preferences, _Keyboard Shortcuts, _Help, A_bout Calculator.
- Adw.AlertDialog "Close All?" / "Are you sure you want to close all open windows?" (`src/gnome-calculator.vala:331`).

## 8. Empty/loading states
Adw.StatusPage icon `edit-find-symbolic`, title "No Results Found" in favorite-currency search (`math-preferences.blp:34-36`). No spinners found.

## 9. Shortcuts (`src/ui/math-shortcuts.blp`)
F10 menu; Ctrl+Alt+K / Ctrl+Alt+T mode shortcuts; Ctrl+B/O/D/H bases (bin/oct/dec/hex); Ctrl+R sqrt, Ctrl+I, Ctrl+P, Ctrl+T; Ctrl+2 square; Alt/Ctrl+0..9 subscript/superscript; Ctrl+C/V copy/paste; Escape clears (tooltip "Clear Display [Escape]").

## 10. Deviations from the HIG
- Mode switcher is a title-position menu button, not a view switcher; window width changes per mode (default width by mode in code).
- `top-bar-style: raised` on ToolbarView (`math-window.blp:121`) while content is cards; HIG toolbar-style page: unverified.
- Hard-coded px sizes (64x44 buttons, 700px clamp) with the 360px min via breakpoint at `699px` (px, not sp).
