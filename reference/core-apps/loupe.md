# Loupe / Image Viewer (org.gnome.Loupe) core-app facts
> Measured from https://gitlab.gnome.org/GNOME/loupe.git @ caf0713, 2026-12-14. Rust (gtk4-rs) + GTK XML (.ui, no Blueprint). Paths repo-relative.

## 1. Window
- `LpWindow` (AdwApplicationWindow): default 600x498, width-request 360, height-request 294 (src/widgets/window.ui:4-7).
- Breakpoints (2): `min-width: 590sp` -> layout-name=wide, narrow-layout=false; `max-width: 590sp` -> layout-name=narrow, narrow-layout=true (window.ui:13-26). Drives AdwMultiLayoutView in image_window.ui and the crop editor.
- Content: AdwToastOverlay > AdwViewStack (transitions on) [LpImageWindow, edit window slot] (window.ui:28-39).
- Fullscreen: headerbar overlays and auto-hides (LpShyBin); title buttons hidden when fullscreen (image_window.ui:71-80).
- gschema has only `show-properties` (default false) (data/org.gnome.Loupe.gschema.xml.in:4).

## 2. Structure (src/widgets/image_window.ui)
`AdwToolbarView` > top: `LpShyBin` > `AdwHeaderBar` (class `fullscreen-osd`); content: `AdwMultiLayoutView`:
- layout "wide": `AdwOverlaySplitView` sidebar-position=end, min-sidebar-width=255, sidebar=properties, show-sidebar bound bidirectionally to properties toggle (:153-156).
- layout "narrow": vertical GtkBox: content, then GtkRevealer slide-up containing properties with class `bottom-properties` (:175-195).
- content slot: `LpDragOverlay` > GtkStack [AdwStatusPage empty, LpImageView].
- Headerbar: start = fullscreen button (view-fullscreen/view-restore-symbolic); end (packing order) = main menu (primary), Image Properties ToggleButton, Edit (crop-symbolic). No title widget (default).
- LpImageView: GtkOverlay with LpSlidingView + two overlay `osd-box` boxes bottom-left (prev/next) and bottom-right (zoom toggle, zoom +/- revealer, level dropdown) (image_view.ui:13-254).
- Edit mode (edit_window.ui): headerbar with Cancel (start) and "_Save" MenuButton `suggested-action` (end); both title buttons hidden. Crop view (edit/crop.ui:65-67): OverlaySplitView end, min-sidebar-width 280, AdwPreferencesPage sidebar; content image has 18 margins (:324-327).

## 3. Sidebar/navigation
- Properties sidebar: min 255 (wide, overlay). Not navigation-sidebar; it is an info panel of AdwPreferencesGroups. No fraction/max set (not found in source).
- Image navigation is prev/next flat buttons in the osd-box and Left/Right keys.

## 4. Spacing
| value | where |
|---|---|
| 24 | properties box spacing + margin-top/bottom (properties_view.ui:11-13) |
| 12 | properties margin-start/end (:14-15); error message padding; drag `overlay-status` margin; error_page buttons spacing (image_page.ui:67) |
| 6 | osd-box padding and inner spacing (style.css:18; image_view.ui:17,61); popover margins/spacing (:120-124); crop grid row/col-spacing; zoom_in/toggle margin-end |
| 18 | osd-box margin (style.css:19); saving overlay spacing (edit_window.ui:33); crop image margins |
| 42 | osd-box margin-bottom/end when `.always-show-scrollbars` (style.css:30-38) |
| 12px radius | `.osd-box` radius (style.css:16) |
| 24 | report button margin-bottom (error_details.ui:60) |
| 64x64 | saving AdwSpinner (edit_window.ui:36-37) |
| 17 | padding-left/right of `menubutton.suggested-action button` (style.css:123-126) |
OSD colors: rgba(240,240,240,.75) light / rgba(0,0,0,.65) dark; high-contrast falls back to --popover-bg-color (style.css:4-27).

## 5. Typography & style classes
- `flat`: all osd-box buttons, rotate buttons in menu, copy buttons. `suggested-action`: Save (menubutton), zoom submit, status-page Open, error "More Information", report. `pill`: status/error/report buttons. `circular`: zoom submit.
- `card` + `monospace` + `.error-message`(0.95em): error text (error_details.ui:39,47). `numeric`: GPS Location row (properties_view.ui:138). `dim-label`: shortcut hints in zoom list (image_view.ui:143). `dimmed`+`caption`: subtitle lines in Save popover (edit_window.ui:103-104). `title-2`: "saving" label (edit_window.ui:44). `menu` on custom popovers. `background` on drag overlay. `property` on all properties rows (GtkAdwaita row style). `devel`.
- Properties AdwActionRows use `subtitle-selectable` and (URI) `subtitle-lines` 1.

## 6. Icons
`open-menu`, `info-outline`, `crop`, `view-fullscreen`, `view-restore`, `go-previous`, `go-next`, `minus-large`, `plus-large`, `zoom-toggle`, `pan-down`, `check-plain`, `object-rotate-left/right`, `edit-mirror-horizontally/vertically`, `aspect-ratio` + `-free/-original/-square/-5to4/-4to3/-3to2/-16to9`, `page-orientation-landscape/portrait`, `image-missing` (error page), `image-round`, `folder-open`, `mark-location`, `edit-copy`, `external-link` (all `-symbolic`). App symbolic `<APP_ID>-symbolic` (image_window.rs:381). Many are bundled in data/icons.

## 7. Preferences / dialogs / menus
- No preferences dialog. Properties panel = 4 title-less `AdwPreferencesGroup`s of AdwActionRow: [Folder, URI] [Image Size, Physical Size, Resolution, Image Format, File Size] [File Created, File Modified] [Location (+copy, +mark-location buttons)] (properties_view.ui:17-155). Row title = field name, value = subtitle.
- Primary menu sections in order: New Window, Open… | Open With…, Print… | Rotate (inline-buttons: rotate-left, rotate-right) | Set as Background…, Delete | Help, Keyboard Shortcuts, About Image Viewer (image_window.ui:3-58).
- Right-click image menu: Open With…, Print… | Rotate | Set as Background…, Delete, Copy (image_page.ui:3-38).
- Zoom popover is hand-built GtkPopover.menu: list 300/200/100/66/50 % (Ctrl+3/2/1 hints) + entry + circular check button (image_view.ui:112-246).
- AlertDialogs: "Save Changes?" (Cancel, Discard[destructive], Save) (edit_window.rs:526-535); "Permanently Delete Image?" (Cancel, Delete[destructive]) (image_window.rs:694-707). Error Details = AdwDialog > ToolbarView > AdwPreferencesPage.
- Shortcuts: AdwShortcutsDialog (data/resources/shortcuts-dialog.ui), sections: General, Navigate Images, Rotate Image, Zoom Image, Pan View, View, Editing.

## 8. Empty/loading states
- Empty: AdwStatusPage title "View and Edit Images", description "Drag and drop images here", child button "_Open Files…" `pill suggested-action` halign center (image_window.ui:219-232). No icon-name set (app icon applied in code, image_window.rs:381).
- Error: AdwStatusPage icon `image-missing-symbolic`, title "Could not Load Image"; vertical box spacing 12 with "More _Information" (suggested+pill) and "_Reload" (pill) (image_page.ui:61-90).
- Loading: AdwSpinner in GtkRevealer crossfade (image_page.ui:46-56). Saving: dark overlay rgba(25,25,25,.8) + 64px spinner + `title-2` label (edit.css:1-3).
- Drop: AdwStatusPage "Drop Image to View" over dashed accent border overlay (drag_overlay.ui:14-15; style.css:71-79).

## 9. Shortcuts (shortcuts-dialog.ui)
Ctrl+C copy; Delete trash; Shift+Delete permanent delete; Ctrl+Shift+O open with; Ctrl+F8 set background; arrows prev/next (RTL-swapped), Home/End; Ctrl+R / Ctrl+Shift+R rotate; Ctrl+plus/minus zoom, Ctrl+0 best fit, Ctrl+1 100%, Ctrl+2 200%; Ctrl+arrows pan; F11 fullscreen, Esc leave; Alt+Return or F9 toggle properties; F10 main menu; E edit; Ctrl+S replace original, Ctrl+Shift+S save as.

## 10. Notable deviations from HIG
- HIG headerbar guidance: window title shown; Loupe sets no title/WindowTitle in the headerbar (image_window.ui:70-138). Intentional for a viewer.
- Hand-built zoom GtkPopover instead of GtkPopoverMenu because of entry focus (image_view.ui:107-111 comment).
- Single-key shortcut `E` for edit; bare-letter accelerators are normally discouraged (shortcuts-dialog.ui:230). (HIG page not checked: unverified.)
- Edit view: both title buttons hidden, Cancel/Save only (edit_window.ui:60-61) - modal-edit pattern.
- Custom OSD overlay chrome (osd-box, 12px radius, translucent bg) rather than libadwaita `osd` class (style.css:15-20).
- Headerbar end buttons ordering: menu rightmost, then properties, then edit (packing). 
