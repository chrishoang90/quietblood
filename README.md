# QuietBlood

A calm, local-first Markdown notebook and folder manager written in **Blood** (`v0.0.30`), modeled after [`quiet-md`](https://github.com/s1dashu/quiet-md).

## Highlights

- **Calm Single-Page Note UX + Markdown Toggle (`Cmd+Shift+M`):** No confusing split panes — write directly on a clean centered page, and flip between the writing canvas and formatted **Note Preview** with one toggle.
- **Slash Commands (`/`):** Type `/` anywhere at the start of a line or after a space (e.g. `/h1`, `/todo`, `/quote`, `/code`, `/divider`, `/image`, `/link`) to open the floating block-insert menu, or click **`/ Insert`**.
- **Real GPU Image Rendering & `.assets/` Paste:** Paste PNG screenshots (`Cmd+Shift+V` or `/image`) directly into `<root>/.assets/` and render PNG/JPEG/BMP/WebP images natively on the GPU (`pkg/image` + `v.image`), with automatic `.assets/` fallback if a note is moved.
- **Auto Folder Sync:** Detects external edits from Finder, Git, VS Code, or AI agents every 2 seconds and refreshes the sidebar and active note automatically.
- **Native macOS Unified Sidebar & SF Symbols:** Borderless sidebar beneath macOS traffic lights, flush note surface with a faint left-edge shadow, live Light/Dark window chrome, native Finder folder picker (`ui.desktop`), Tabs (`Cmd+W`), Command Palette (`Cmd+K` / `Cmd+J`), 3-Column layout, Outline drawer, clickable checkboxes, clickable `[[wikilink]]` chips, inline Rename, Reveal in Finder, and `.trash` soft-delete with Undo.
- **Companion CLI (`bnote`):** Shares `qb_core` for humans and AI coding agents (`ls`, `search`, `new`, `read`, `preview`, `move`, `trash`, `seed`).

## Keyboard Shortcuts (macOS)

| Shortcut | Action |
|---|---|
| `/` | Open Slash Command block menu while writing |
| `Cmd+Shift+M` | Toggle **Preview Note** ↔ **Edit Markdown** |
| `Cmd+K` / `Cmd+J` | Quick Search & Command Palette |
| `Cmd+N` | New note in active folder |
| `Cmd+B` / `Cmd+I` / `Cmd+Shift+T` | Insert Bold / Italic / To-do checkbox |
| `Cmd+Shift+V` | Paste PNG screenshot into `.assets/` |
| `Cmd+\` | Toggle sidebar |
| `Cmd+W` | Close active tab |
| `Cmd+S` | Save active note |
| `Cmd+Shift+D` | Toggle Light / Dark appearance |
| `Escape` | Close Slash menu / Command Palette / inline bars |

## Install as a Native macOS App (`QuietBlood.app`)

```sh
export PATH="$HOME/.blood/bin:$PATH"
git pull
./scripts/build-macos-app.sh --install
```

This builds release binaries (`QuietBlood` + `bnote`), generates a native macOS `AppIcon.icns`, and installs **`/Applications/QuietBlood.app`** so you can launch it directly from Spotlight.

Or run directly in development mode:
```sh
blood run qb_app.main -- ~/QuietBloodNotes
```
