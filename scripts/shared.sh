#!/usr/bin/env bash
# Works with the code buddi shares with blankr.
#
#   scripts/shared.sh path             where the pinned copy of the shared code is
#   scripts/shared.sh rev              the revision Cargo.toml pins
#   scripts/shared.sh branch           the blankr. branch newer shared code comes from
#   BUDDI_SHARED=../blankr scripts/shared.sh cargo build
#                                      any cargo command against a local copy instead,
#                                      leaving Cargo.toml and Cargo.lock as they were
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
URL="https://github.com/sabiqsabry/blankr"
# Becomes main once the Rust version of blankr. is merged there.
BRANCH="${BLANKR_BRANCH:-rust-rewrite}"

case "${1:-}" in
  branch)
    echo "$BRANCH"
    ;;
  rev)
    sed -n 's/^blankr-panel = .*rev = "\([0-9a-f]*\)".*/\1/p' Cargo.toml
    ;;
  path)
    # The checkout holding the panel library: two folders above its manifest.
    cargo metadata --format-version 1 --locked |
      python3 -c 'import json,sys,pathlib; print(next(pathlib.Path(p["manifest_path"]).parents[2] for p in json.load(sys.stdin)["packages"] if p["name"] == "blankr-panel"))'
    ;;
  cargo)
    shift
    local_copy="$(cd "${BUDDI_SHARED:?set BUDDI_SHARED to a copy of the blankr repository}" && pwd)"
    saved="$(mktemp)"
    had_lock=0
    [[ -f Cargo.lock ]] && { cp Cargo.lock "$saved"; had_lock=1; }
    restore() {
      if [[ $had_lock == 1 ]]; then cp "$saved" Cargo.lock; fi
      rm -f "$saved"
    }
    trap restore EXIT
    command="$1"
    shift
    cargo "$command" --config "patch.'$URL'.blankr-panel.path='$local_copy/crates/panel'" "$@"
    ;;
  *)
    sed -n '2,9p' "$0" >&2
    exit 2
    ;;
esac
