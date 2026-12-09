# Working on buddi

## Two products, one shared codebase

| | buddi (this repository) | blankr. (`github.com/sabiqsabry/blankr`) |
|---|---|---|
| What it is | The productivity panel on its own | Text editor with the same panel inside |
| Editor | No | Yes |
| Panel: Quick Notes, Clipboard, Recorder, System Monitor, App Manager, Cleaner, Other | Yes | Yes |
| Name, icon, app id, version, releases | Its own | Its own |
| App id | `com.buddi.app` | `com.blankr.app` |

**Names.** Write **buddi** in lowercase without a full stop, and **blankr.** in lowercase with one, everywhere people can read them.

## Where changes go

The panel's code is **not here**. It lives in the blankr. repository (`crates/core`, `store`, `ui`, `monitor`, `recorder`, `panel`), and this repository builds it at the commit pinned in `Cargo.toml`. Never copy shared code here.

| Change | Make it in |
|---|---|
| Anything the panel does or looks like | blankr., then update the pin here |
| buddi's name, id, data folder, shortcuts | blankr. `crates/ui/src/product.rs` (`BUDDI`) |
| Icon, packaging, installer, CI, releases, docs | here |
| Editor features | blankr. only; never here |

Every panel change must reach both products: change it in blankr., test and push there, then here run `scripts/update-shared.sh <commit>`, test, update docs, commit and push. A change that arrives from a buddi report follows the same path.

## Checks

```bash
scripts/cargo.sh clippy --all-targets --locked -- -D warnings
scripts/build-macos.sh --universal --dmg
BUDDI_SHARED=<local blankr checkout> scripts/build-macos.sh      # try shared changes first
BUDDI_TEST_HOOKS=1 BUDDI_BUNDLE_ID=com.buddi.test scripts/build-macos.sh
```

CI builds both systems and drives the Windows app with the shared `scripts/test-windows.ps1` from the pinned blankr. commit.

## Releases

Visitors download from GitHub Releases, and the owner's website links to the files directly. Follow [docs/releasing.md](docs/releasing.md):

- Version in `Cargo.toml`, notes in `docs/release-notes/vX.Y.Z.md`, **CI** and **Real recording** green on `main`, then push the tag `vX.Y.Z`. The workflow publishes and then verifies the downloads; the release is done when **Verify release** passes.
- Never rename `buddi-macOS-universal.dmg`, `buddi-Windows-x64-Setup.exe` or `buddi-Windows-x64-portable.zip`: website links depend on them.
- A change to shared code is finished only when both products are updated, tested and released.

## Safety

- Test a Mac copy under a separate bundle id. Never change the system appearance, start a real event tap or keyboard hook, take focus or cover the user's work.
- Recorder tests on someone's computer must not capture what is on their screen, listen to their microphone or write to their Desktop: use `CFFIXED_USER_HOME` and `BLANKR_TEST_DESKTOP_ONLY=1` (test builds only). Test builds make up their sound; never set `BLANKR_TEST_MICROPHONE=real` there.
- Test hooks must never ship.
- Keep downloads and build output inside the project folder (`scripts/cargo.sh`, not plain `cargo`, on macOS), and leave no copies, caches or test builds elsewhere on the computer.
- buddi and blankr. can be installed together: they must never share data, shortcuts, window titles or login entries.
- Never delete people's notes, history or settings.

## More

[Shared code](docs/shared-code.md) · [Brand](docs/brand.md) · [Releasing](docs/releasing.md)
