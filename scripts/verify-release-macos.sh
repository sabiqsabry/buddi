#!/usr/bin/env bash
# Checks the macOS download of a published release the way a visitor gets it:
#   scripts/verify-release-macos.sh v1.0.0
# On a build machine (CI) it also starts the downloaded app; elsewhere it only inspects it,
# so that it never runs beside, or touches the data of, an installed copy.
set -euo pipefail

TAG="${1:?usage: scripts/verify-release-macos.sh vX.Y.Z}"
VERSION="${TAG#v}"
RELEASES="https://github.com/sabiqsabry/buddi/releases"
WORK="$(mktemp -d)"
MOUNT="$WORK/image"
cleanup() {
  hdiutil detach "$MOUNT" -quiet 2>/dev/null || true
  rm -rf "$WORK"
}
trap cleanup EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }
fetch() { curl -fsSL --retry 5 --retry-delay 5 -o "$WORK/$1" "$RELEASES/download/$TAG/$1"; }

fetch SHA256SUMS.txt
for file in buddi-macOS-universal.dmg "buddi-$VERSION-macOS-universal.dmg"; do
  fetch "$file"
  (cd "$WORK" && grep " $file\$" SHA256SUMS.txt | shasum -a 256 -c -)
  curl -fsSIL --retry 5 -o /dev/null "$RELEASES/latest/download/$file" || fail "the latest link for $file"
done

hdiutil attach "$WORK/buddi-macOS-universal.dmg" -nobrowse -readonly -quiet -mountpoint "$MOUNT"
[[ -L "$MOUNT/Applications" ]] || fail "the disk image has no shortcut to Applications"
ditto "$MOUNT/buddi.app" "$WORK/buddi.app"
APP="$WORK/buddi.app"
program="$APP/Contents/MacOS/buddi"
codesign --verify --deep --strict "$APP"
[[ $(plutil -extract CFBundleShortVersionString raw "$APP/Contents/Info.plist") == "$VERSION" ]] || fail "wrong version"
[[ $(plutil -extract CFBundleIdentifier raw "$APP/Contents/Info.plist") == com.buddi.app ]] || fail "wrong app id"
# macOS ends a program that asks to use the microphone without saying why.
plutil -extract NSMicrophoneUsageDescription raw "$APP/Contents/Info.plist" >/dev/null || fail "no reason given for the microphone"
processors="$(lipo -archs "$program")"
[[ $processors == *x86_64* && $processors == *arm64* ]] || fail "$program is only for $processors"
if grep -qa BLANKR_TEST_ "$program"; then fail "$program carries test hooks"; fi
echo "The download is complete, signed, version $VERSION, for Apple silicon and Intel."

# macOS keeps permissions across updates only for a requirement that names the signing
# certificate (docs/signing.md). A warning, not a failure: older releases are ad hoc.
for bundle in "$APP"; do
  requirement="$(codesign -dr - "$bundle" 2>/dev/null | sed -n 's/^#* *designated => //p')"
  echo "Identity macOS will remember for $(basename "$bundle"): $requirement"
  if [[ $requirement != *"certificate leaf"* ]]; then
    warning="$(basename "$bundle") is not signed with the certificate: an update loses its permissions"
    if [[ -n ${GITHUB_ACTIONS:-} ]]; then echo "::warning::$warning"; else echo "WARNING: $warning" >&2; fi
  fi
done

if [[ -n ${CI:-} ]]; then
  "$program" &
  started=$!
  sleep 10
  kill -0 "$started" || fail "buddi stopped by itself"
  kill "$started"
  echo "buddi runs on this $(uname -m) Mac with macOS $(sw_vers -productVersion)."
fi
