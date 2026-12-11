# Shared code

buddi and blankr. run the same panel. It is written once, in the [blankr. repository](https://github.com/sabiqsabry/blankr), and buddi builds it at one pinned commit.

```
blankr. repository                      buddi repository
  crates/core   crates/store
  crates/ui     crates/monitor
  crates/recorder
  crates/panel  ◄──────── Cargo.toml: blankr-panel = { git, rev }
  crates/editor (blankr. only)            src/main.rs   blankr_panel::run(&BUDDI)
```

`src/main.rs` is the whole program: it names the product. Everything that differs between the two (name, app id, data folder, default shortcuts, whether there is an editor) is one small table in `crates/ui/src/product.rs`.

blankr.'s panel is an app inside blankr.app with the editor's identifier, and a small program of its own is its login item (`login_helper` in that table). buddi is a single app and is its own login item, so none of that packaging applies here.

## Why pin a commit

A release of buddi is built from exactly the code that was tested with it. Nothing changes under it until someone moves the pin.

## Moving to newer shared code

```bash
scripts/update-shared.sh <full commit id>
```

It updates `Cargo.toml`, `Cargo.lock` and the third-party notices, then lints, tests and builds. Review the printed comparison link, update anything the changes affect (docs, version), commit and push. CI then builds both systems and drives the Windows app.

A weekly workflow fails if the shared folders have moved on and buddi has not.

## Trying a change before it is committed

```bash
BUDDI_SHARED=../blankr scripts/build-macos.sh
BUDDI_SHARED=../blankr scripts/shared.sh cargo clippy --all-targets
```

Both leave `Cargo.toml` and `Cargo.lock` as they were. Releases never use this.

## Running both

The two can be installed side by side. They keep separate data, settings and login entries, and buddi's default shortcuts add Shift. If both record clipboard history, each says so in its settings.

| | buddi | blankr. panel |
|---|---|---|
| App id | `com.buddi.app` | `com.blankr.app` (shared with its editor) |
| Data on macOS | `~/Library/Application Support/buddi` | `~/Library/Application Support/Blankr` |
| Data on Windows | `%APPDATA%\buddi` | `%APPDATA%\Blankr` |
| Clipboard history | ⌃⇧⌘V / Ctrl+Alt+Shift+V | ⌃⌘V / Ctrl+Alt+V |
| Quick notes | ⌃⇧⌘N / Ctrl+Alt+Shift+N | ⌃⌘N / Ctrl+Alt+N |

Notes and history are not copied between them.
