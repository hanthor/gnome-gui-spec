# Contacts (org.gnome.Contacts) core-app facts
> Measured from https://gitlab.gnome.org/GNOME/gnome-contacts @ e4ea76b, 2026-12-11. Blueprint (.blp) + Vala. Paths repo-relative.

## 1. Window
- `Adw.ApplicationWindow`: default 800x600, width-request 360, height-request 240 (`data/ui/contacts-main-window.blp:91-94`). Setup window: 800x600, width-request 360 (`contacts-setup-window.blp:6-8`).
- Breakpoint: `max-width: 560sp` -> `content_box.collapsed: true` (`contacts-main-window.blp:326-332`). Only one.

## 2. Structure
- Window > `Adw.ToastOverlay` > `Adw.NavigationSplitView content_box` (`contacts-main-window.blp:126-127`).
- Sidebar page "Contacts" > `Adw.ToolbarView`: top `Adw.HeaderBar` (start: `list-add-symbolic` "Add New Contact"; end: primary MenuButton `open-menu-symbolic`, selection Button `selection-mode-symbolic` "Select Contacts", hidden Cancel button); top `Adw.Bin.toolbar` > `SearchEntry` "Search contacts" (search-delay 500); content Stack: `Adw.Spinner` (dim-label) / list; bottom `Revealer` (slide_up) with `.toolbar` Box: Export, Link (start), Delete (`destructive-action`, end) (`:134-266`).
- Content page "Select a Contact" > `Adw.ToolbarView`: `Adw.HeaderBar right_header` (`show-title: false`; start hidden Cancel; end: Edit `document-edit-symbolic`, "Contact Menu" `view-more-symbolic`; suggested-action "_Done" in edit mode) (`:268-322`).
- Contact pane (`contacts-contact-pane.blp`): Stack: none-selected `Adw.StatusPage` (icon `contact`, "Select a Contact"); sheet = ScrolledWindow (hscroll never) > `Adw.Clamp` max 500 (class `contacts-sheet-container`); editor Clamp binds same max-size (`:13-52`).

## 3. Sidebar / navigation
- `sidebar-width-fraction: 0.3`, `min-sidebar-width: 260`, `max-sidebar-width: 360` (`contacts-main-window.blp:128-130`).
- List: `GtkListView` with classes `contact-list` + `navigation-sidebar` (`src/contacts-contact-list.vala:45-46`). Section headers: Gtk.Label `heading` + `dim-label`, halign start (`:118-126`); first section text "Favorites" (`:136`). Header CSS padding `0 6px`.
- Row: HBox spacing 12 (`:187`), class `contact-list-row` (padding `6px 0`, `data/style.css`), avatar `LIST_AVATAR_SIZE = 48` (`:150`), name label ellipsize END, selection checkbutton with `selection-mode` class in selection mode (`:209`).

## 4. Spacing
| value | where |
|---|---|
| 24px 12px | `.contacts-sheet-container/.contacts-contact-editor-container` margin (`data/style.css`) |
| border-spacing 24px | `.contacts-sheet`, `.contact-editor-group`, `.contacts-persona-editor` |
| border-spacing 12px, margin-bottom 12px | `.contacts-sheet-header` / editor header |
| margin-top 24 (non-first), 12px 12px icon margin | `.contacts-editor-property`, `.contacts-property-icon` |
| padding 10px 0 | editor main-widget buttons; 6px top/bottom for address/role |
| editor label: margin-top 24, margin-bottom 6, min-height 34 | mimics PreferencesGroup title |
| QR dialog: box spacing 24, margins 32, QR card padding 12 white | `contacts-qr-code-dialog.blp:19-24`, css |
| action bar Box spacing 6, margin-end 6 | `contacts-main-window.blp:219-223` |
- Avatars: profile 128 (`src/contacts-contact-pane.vala:10`), list 48; contact popover name font-size 20px; `.contacts-cutout-button` radius 9999px padding 2px.
- Dialogs: import 400x400 (`contacts-import-dialog.blp:6-7`); QR 400x550 (`contacts-qr-code-dialog.blp:6-7`); crop/avatar selector unmeasured.

## 5. Style classes
`navigation-sidebar`, `heading`+`dim-label` (list section headers), `title-1` (contact name in sheet, `contacts-contact-sheet.vala:161`; QR dialog name), `toolbar` (search bin, action bar), `suggested-action` (Done, import), `destructive-action` (Delete), `circular` (avatar edit/remove buttons), `card` (QR image), `flat` (address entries, `contacts-contact-editor.vala:741`), `dim-label` (spinner), `header/prefixes/icon/title/subtitle/suffixes` (ContactSheetRow, a custom `Adw.PreferencesRow` imitating ActionRow, `contacts-contact-sheet-row.blp`). No `numeric`/`monospace`/`caption`.

## 6. Icons
`list-add-symbolic`, `open-menu-symbolic`, `selection-mode-symbolic`, `document-edit-symbolic`, `view-more-symbolic`, `user-trash-symbolic`, `go-next-symbolic`, `avatar-default-symbolic`, `mail-send-symbolic`, `mail-unread-symbolic`, `phone-symbolic`, `mark-location-symbolic`; full-colour/non-symbolic property icons in code: `birthday`, `building`, `chat`, `note`, `website`, `image-round`; status icon `contact`; app icon `gnome-contacts`.

## 7. Preferences / dialogs / menus
- Preferences: `Adw.PreferencesDialog` with single `Adw.PreferencesPage` "Address Books", rows (`Adw.ActionRow` AddressbookRow) built in code (`contacts-preferences-window.blp`, `contacts-accounts-list.vala:80`).
- `Adw.AlertDialog`: "Contact not found", "Primary address book not found", "Discard changes?" (responses cancel/discard) (`contacts-app.vala:103,164,227`, `contacts-main-window.vala:459-462`). Shortcuts via `Adw.ShortcutsDialog`.
- Primary menu (`contacts-main-window.blp:5-55`): section "List Contacts By:" [_First Name, _Surname via `win.sort-on`] | _Import From File..., _Export All Contacts... | _Preferences, _Keyboard Shortcuts, _Help, _About Contacts.
- Contact menu (`:57-88`): Mark as Favorite / Unmark as Favorite (hidden-when action-disabled), Share as QR Code, Export | Delete Contact.
- Editor: per-property sections as PreferencesGroup-like Boxes with custom CSS; show-more row start icon `view-more-symbolic` (`contacts-contact-editor.vala:188`).

## 8. Empty / loading
- No selection: StatusPage icon `contact`, title "Select a Contact", no description. Setup: StatusPage "Welcome" + description "Please select your main address book: ..." (`contacts-setup-window.blp:39-41`). Loading: `Adw.Spinner` (class `dim-label`) (`main-window.blp:190`), import dialog also `Adw.Spinner` (`contacts-import-dialog.vala:67`). Empty-list placeholder: not found in source.

## 9. Shortcuts (`contacts-main-window.blp:97-124`, `contacts-shortcuts-dialog.blp`)
Ctrl+N new contact; Ctrl+F focus search; Escape cancel; Ctrl+Return save edit; Ctrl+Delete delete marked contacts; F10 open menu; F1 help, Ctrl+, preferences, Ctrl+Q quit (`src/contacts-app.vala:258-260`).

## 10. HIG deviations
- HIG menus.md: primary menu "above the sidebar" - matches (menu in sidebar header). Primary menu contains Help, Preferences, Shortcuts, About as HIG lists.
- HIG: header bar title - content-pane header uses `show-title: false` (blank bar); page title "Select a Contact" never visible (`:274-276`).
- Primary menu mixes a radio-style sort section with labelled section header "List Contacts By:" - unusual, not in HIG menus.md.
- Custom CSS reimplements PreferencesGroup/ActionRow look (`data/style.css` "Mimick the style of preferencesgroup") rather than using AdwPreferencesGroup in the editor.
- Contact "more" menu uses `view-more-symbolic` in the header; HIG ui-icons.md not compared (unverified).
