# Releasing

buddi has its own version number and releases, independent of blankr.

1. Decide whether to move the shared code first: `scripts/update-shared.sh` (see [shared code](shared-code.md)).
2. Set the new version in `Cargo.toml` and run `cargo check` so `Cargo.lock` follows.
3. On macOS, raise the default build number in `scripts/build-macos.sh`.
4. Commit, then tag and push:

   ```bash
   git tag v1.0.0 && git push origin main v1.0.0
   ```

The **Release** workflow builds and tests both systems, then publishes a GitHub Release with:

| File | Use |
|---|---|
| `buddi-macOS.dmg`, `buddi-<version>-macOS.dmg` | macOS download |
| `buddi-Windows-Setup.exe`, `buddi-<version>-Windows-Setup.exe` | Windows installer |
| `buddi-<version>-Windows-portable.zip` | Windows without installing |
| `SHA256SUMS.txt` | Checksums |

## The website

Download links to the fixed names always serve the newest release:

```
https://github.com/sabiqsabry/buddi/releases/latest/download/buddi-macOS.dmg
https://github.com/sabiqsabry/buddi/releases/latest/download/buddi-Windows-Setup.exe
```

**These links work for visitors only while the repository is public.** While it is private, host the files with the website instead.

Logo files for the website are in `assets/brand`.

## Signing

Builds are signed ad hoc on macOS and not signed on Windows, so each shows a warning on first launch. Removing the warnings needs an Apple Developer ID with notarisation, and a Windows code-signing certificate.

## Updating an installation

- macOS: quit buddi from its menu, then drag the new app over the old one.
- Windows: run the new installer. It closes the running app first.

Notes, history and settings are kept.
