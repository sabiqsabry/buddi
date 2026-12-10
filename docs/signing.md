# Signing

macOS ties permissions such as Accessibility to the program's signature. An ad-hoc build is a new app after every update; builds signed with one certificate keep the permission. buddi uses the same self-signed certificate as blankr., `blankr. code signing`; its own identifier (`com.buddi.app`) keeps it a separate app. The why, the evidence, where the key is kept and what to do if it changes are in [blankr.'s signing document](https://github.com/sabiqsabry/blankr/blob/main/docs/signing.md). The certificate does not remove the first-launch warning.

## Local builds

    BUDDI_SIGN_IDENTITY="blankr. code signing" scripts/build-macos.sh

The script prints the identity macOS will remember. Without the variable it signs ad hoc and says so. `BUDDI_SIGN_KEYCHAIN` names the keychain file if the certificate is not in the search list. `BUDDI_ADHOC_STABLE_DR=1` (ad hoc, requirement naming only the app id) is off by default, and weaker.

## CI

`.github/actions/macos-signing` imports the secrets `MACOS_SIGNING_P12` and `MACOS_SIGNING_PASSWORD` into a temporary keychain before the universal build in `ci.yml` (which `release.yml` publishes). Without them the build is ad hoc, with a warning. Test builds (`com.buddi.test`) stay ad hoc.

## What people see

After the first update to a signed release, they turn buddi off and on again in Accessibility once. Later updates keep it.
