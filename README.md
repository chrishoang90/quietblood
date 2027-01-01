# QuietBlood

A local-first Markdown notebook and folder manager written in **Blood** (`v0.0.30`), inspired by [`quiet-md`](https://github.com/s1dashu/quiet-md).

## Architecture

- **`core/` (`qb_core`)** — Pure folder tree & Markdown engine (`needs { std.sys.Fs, std.sys.Clock }`), fully unit-tested in memory with `std.sys.MemFs`:
  - Multi-folder real-directory scanning (ignores `.trash`, `.assets`, `.git`, dotfiles)
  - Pinned notes & per-view sorting (`NameAsc`, `ModifiedDesc`)
  - Atomic saves (`std.sys.Fs.write_atomic`), collision-safe note creation, safe `.trash` soft-delete, and file-operation Undo
  - Structured Markdown block parser + `.assets/` fallback image resolver + `[[wikilink]]` extraction + `md.to_html` / `md.to_ansi`
  - Case-insensitive multi-folder full-text search
- **`app/` (`qb_app`)** — Native GPU desktop app using Blood's `ui` + `ui.app` (Metal/AppKit on macOS, wgpu on Linux, D3D12 on Windows):
  - Borderless sidebar directly on the window background + flush note surface with subtle left shadow
  - Folder Page (List / Card views + inline `+ New Note` + subfolder stacks)
  - Note View (`Edit` / `Split` / `Preview` modes with `ui.SharedDocument` multiline GPU editor + IME support)
  - Toggleable 2-Column / 3-Column layout, Light / Dark paper palette, live multi-folder search, `+Dir` attach folder bar, and Trash Undo
- **`cli/` (`qb_cli` / `bnote`)** — Companion CLI sharing `qb_core` for humans and AI coding agents (`ls`, `search`, `new`, `read`, `preview`, `move`, `trash`, `seed`).

## Run on macOS (Apple Silicon)

```sh
# 1. Install Blood (if not installed yet)
curl -fsSL https://blood-lang.org/install.sh | sh
export PATH="$HOME/.blood/bin:$PATH"

# 2. Check & run all tests
blood check
blood test

# 3. Launch the native GPU desktop app (defaults to ~/QuietBloodNotes, or pass any folder)
blood run qb_app.main -- ~/Notes

# 4. Build standalone binaries
blood build qb_app.main -o ./quietblood
blood build qb_cli.main -o ./bnote

# 5. Try the companion CLI
./bnote seed ./demo-notes
./bnote ls ./demo-notes
./bnote search "atomic" ./demo-notes
./bnote preview ./demo-notes/Welcome.md
```
