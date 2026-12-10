#!/usr/bin/env bash
# Builds buddi.app (and, with --dmg, the disk image) into dist/.
#
#   scripts/build-macos.sh                 this Mac's processor only (fast)
#   scripts/build-macos.sh --universal     Apple silicon and Intel
#   scripts/build-macos.sh --universal --dmg
#
# BUDDI_BUNDLE_ID builds a separate test copy that shares nothing with the installed app.
# BUDDI_TEST_HOOKS=1 adds the hooks automated tests use; never for a release.
# BUDDI_SHARED=../blankr builds against a local copy of the shared code (not for releases).
#
# Signing (see docs/signing.md). macOS ties the Accessibility permission to the code's
# identity, so a build that is signed differently every time is a new app after every
# update and people have to grant the permission again.
#   BUDDI_SIGN_IDENTITY   name or SHA-1 of a code signing certificate. Every build signed
#                         with the same one keeps its permissions. Unset: ad-hoc signing.
#   BUDDI_SIGN_KEYCHAIN   keychain file holding it (default: the keychains in the search list).
#   BUDDI_ADHOC_STABLE_DR=1  ad-hoc builds with a requirement that names only the app id.
#                         Not verified with macOS's permission database and weaker (any ad-hoc
#                         program with that id would match), so it is off unless asked for.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
. scripts/cargo-env.sh
UNIVERSAL=0
DMG=0
for argument in "$@"; do
  case "$argument" in
    --universal) UNIVERSAL=1 ;;
    --dmg) DMG=1 ;;
    *) echo "unknown option: $argument" >&2; exit 2 ;;
  esac
done

VERSION="$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)"
BUILD="${BUDDI_BUILD:-6}"
BUNDLE_ID="${BUDDI_BUNDLE_ID:-com.buddi.app}"
export MACOSX_DEPLOYMENT_TARGET=13.0
TARGET_DIR="${CARGO_TARGET_DIR:-$ROOT/target}"
DIST="$ROOT/dist"
APP="$DIST/buddi.app"

if [[ $UNIVERSAL == 1 ]]; then
  TARGETS=(aarch64-apple-darwin x86_64-apple-darwin)
else
  TARGETS=("$(rustc -vV | sed -n 's/^host: //p')")
fi
FEATURES=()
if [[ ${BUDDI_TEST_HOOKS:-0} == 1 ]]; then
  [[ $BUNDLE_ID == com.buddi.app ]] && { echo "test hooks need a separate BUDDI_BUNDLE_ID" >&2; exit 2; }
  FEATURES=(--features test-hooks)
fi
SIGN_IDENTITY="${BUDDI_SIGN_IDENTITY:-}"
SIGN_KEYCHAIN="${BUDDI_SIGN_KEYCHAIN:-}"
if [[ -n $SIGN_IDENTITY ]]; then
  # Without -v: a self-signed certificate is listed as not trusted, and signs all the same.
  # (No grep -q: leaving early would fail the pipeline under pipefail.)
  security find-identity -p codesigning ${SIGN_KEYCHAIN:+"$SIGN_KEYCHAIN"} | grep -F "$SIGN_IDENTITY" >/dev/null ||
    { echo "signing identity \"$SIGN_IDENTITY\" not found; see docs/signing.md" >&2; exit 1; }
  echo "Signing with \"$SIGN_IDENTITY\": permissions macOS has granted survive updates."
else
  echo "Signing ad hoc: macOS will treat every build as a new app and ask for Accessibility again." >&2
  echo "(Set BUDDI_SIGN_IDENTITY to keep permissions across updates: docs/signing.md)" >&2
fi

# sign <path> <identifier>
sign() {
  if [[ -n $SIGN_IDENTITY ]]; then
    # The default requirement is then: identifier "<id>" and certificate leaf = H"<hash>".
    codesign --force --sign "$SIGN_IDENTITY" ${SIGN_KEYCHAIN:+--keychain "$SIGN_KEYCHAIN"} --timestamp=none "$1"
  elif [[ ${BUDDI_ADHOC_STABLE_DR:-0} == 1 ]]; then
    codesign --force --sign - --timestamp=none -r="designated => identifier \"$2\"" "$1"
  else
    codesign --force --sign - --timestamp=none "$1"
  fi
}

CARGO=(scripts/shared.sh cargo)
[[ -z ${BUDDI_SHARED:-} ]] && CARGO=(cargo)
LOCKED=(--locked)
[[ -n ${BUDDI_SHARED:-} ]] && LOCKED=()
for target in "${TARGETS[@]}"; do
  "${CARGO[@]}" build --release ${LOCKED[@]+"${LOCKED[@]}"} --target "$target" ${FEATURES[@]+"${FEATURES[@]}"}
done

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
# One executable holding every requested processor type.
inputs=()
for target in "${TARGETS[@]}"; do inputs+=("$TARGET_DIR/$target/release/buddi"); done
lipo -create "${inputs[@]}" -output "$APP/Contents/MacOS/buddi"
sed -e "s/__BUNDLE_ID__/$BUNDLE_ID/" -e "s/__VERSION__/$VERSION/" -e "s/__BUILD__/$BUILD/" \
  packaging/macos/Info.plist > "$APP/Contents/Info.plist"
plutil -lint -s "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"
xcrun actool assets/macos/Assets.xcassets --compile "$APP/Contents/Resources" --platform macosx \
  --minimum-deployment-target "$MACOSX_DEPLOYMENT_TARGET" --app-icon AppIcon \
  --output-partial-info-plist "$TARGET_DIR/icon.plist" > /dev/null
cp THIRD_PARTY_NOTICES.md "$APP/Contents/Resources/"
sign "$APP" "$BUNDLE_ID"
codesign --verify --deep --strict "$APP"
echo "Built $APP ($VERSION)"
echo "Identity macOS will remember: $(codesign -dr - "$APP" 2>/dev/null | sed -n 's/^#* *designated => //p')"

if [[ $DMG == 1 ]]; then
  # The processors the download runs on, as its name says.
  case "$UNIVERSAL ${TARGETS[0]}" in
    1*) ARCH=universal ;;
    *aarch64*) ARCH=arm64 ;;
    *) ARCH=x64 ;;
  esac
  STAGE="$(mktemp -d)"
  trap 'rm -rf "$STAGE"' EXIT
  ditto "$APP" "$STAGE/buddi.app"
  ln -s /Applications "$STAGE/Applications"
  IMAGE="$DIST/buddi-$VERSION-macOS-$ARCH.dmg"
  rm -f "$IMAGE"
  hdiutil create -quiet -volname "buddi" -srcfolder "$STAGE" -ov -format UDZO -imagekey zlib-level=9 "$IMAGE"
  cp "$IMAGE" "$DIST/buddi-macOS-$ARCH.dmg"
  ls -lh "$IMAGE"
fi
