# Working on buddi

## Two products, one shared codebase

| | buddi (this repository) | blankr. (`github.com/sabiqsabry/blankr`) |
|---|---|---|
| What it is | The productivity panel on its own | Text editor with the same panel inside |
| Editor | No | Yes |
| Panel: Quick Notes, Clipboard History, System Monitor, Other | Yes | Yes |
| Name, icon, app id, version, releases | Its own | Its own |
| App id | `com.buddi.app` | `com.blankr.app` |

**Names.** Write **buddi** in lowercase without a full stop, and **blankr.** in lowercase with one, everywhere people can read them.

## Where changes go

The panel's code is **not here**. It lives in the blankr. repository (`crates/core`, `store`, `ui`, `monitor`, `panel`), and this repository builds it at the commit pinned in `Cargo.toml`. Never copy shared code here.

| Change | Make it in |
|---|---|
| Anything the panel does or looks like | blankr., then update the pin here |
| buddi's name, id, data folder, shortcuts | blankr. `crates/ui/src/product.rs` (`BUDDI`) |
| Icon, packaging, installer, CI, releases, docs | here |
| Editor features | blankr. only; never here |

Every panel change must reach both products: change it in blankr., test and push there, then here run `scripts/update-shared.sh <commit>`, test, update docs, commit and push. A change that arrives from a buddi report follows the same path.

## Checks

```bash
cargo clippy --all-targets --locked -- -D warnings
scripts/build-macos.sh --universal --dmg
BUDDI_SHARED=<local blankr checkout> scripts/build-macos.sh      # try shared changes first
BUDDI_TEST_HOOKS=1 BUDDI_BUNDLE_ID=com.buddi.test scripts/build-macos.sh
```

CI builds both systems and drives the Windows app with the shared `scripts/test-windows.ps1` from the pinned blankr. commit.

## Safety

- Test a Mac copy under a separate bundle id. Never change the system appearance, start a real event tap or keyboard hook, take focus or cover the user's work.
- Test hooks must never ship.
- buddi and blankr. can be installed together: they must never share data, shortcuts, window titles or login entries.
- Never delete people's notes, history or settings.

## More

[Shared code](docs/shared-code.md) · [Brand](docs/brand.md) · [Releasing](docs/releasing.md)
