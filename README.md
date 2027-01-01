# QuietBlood

A calm, local-first Markdown notebook and folder manager written in **Blood** (`v0.0.30`), modeled after [`quiet-md`](https://github.com/s1dashu/quiet-md).

## Highlights

- **Native macOS Unified Sidebar & SF Symbols:** Borderless sidebar sitting directly on the window background beneath macOS traffic lights + flush note surface with a faint left-edge shadow, live Light/Dark window chrome, and native SF Symbols.
- **Real Folder Management:** Click the **Add Folder** icon to open the native macOS Finder folder picker (`ui.desktop`) and attach any folder on disk. All folders, pins, theme, sort order, and layout persist automatically in `~/.config/quietblood/config.json`.
- **Folder Page (List & Cards) + 3-Column Mode:** Click any folder to view subfolders as cards, switch between List and Card views, create notes or subfolders inline, or toggle 3-Column mode (`Folders | Notes with excerpts | Active Note`).
- **Tabs, Command Palette (`Cmd+K` / `Cmd+J`), & Outline Drawer:** Multi-note tabs with `Cmd+W`, frosted Quick Search & Action Palette, and a toggleable Document Outline drawer.
- **Interactive Markdown & Local Assets:**
  - `Edit | Split | Read` segmented mode switcher (`ui.SharedDocument` multiline GPU editor with AppKit IME support)
  - Click checkboxes directly in Read/Split mode to toggle `- [ ]` ↔ `- [x]` on disk
  - Click `[[wikilink]]` chips to jump to (or create) linked notes
  - Paste PNG screenshots (`Cmd+Shift+V` or the Photo button) directly into `<root>/.assets/` with fallback resolution if a note moves
  - Inline Rename, Reveal in Finder, atomic saves, and `.trash` soft-delete with Undo
- **Companion CLI (`bnote`):** Shares `qb_core` for humans and AI coding agents (`ls`, `search`, `new`, `read`, `preview`, `move`, `trash`, `seed`).

## Keyboard Shortcuts (macOS)

| Shortcut | Action |
|---|---|
| `Cmd+K` / `Cmd+J` | Quick Search & Command Palette |
| `Cmd+N` | New note in active folder |
| `Cmd+\` | Toggle sidebar |
| `Cmd+W` | Close active tab |
| `Cmd+S` | Save active note |
| `Cmd+Shift+V` | Paste PNG screenshot into `.assets/` |
| `Cmd+Shift+D` | Toggle Light / Dark appearance |
| `Escape` | Close Command Palette / inline bars |

## Run on macOS (Apple Silicon)

```sh
export PATH="$HOME/.blood/bin:$PATH"
git pull
blood pkg fetch
blood test
blood run qb_app.main -- ~/QuietBloodNotes
```
