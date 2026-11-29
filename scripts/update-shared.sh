#!/usr/bin/env bash
# Moves buddi to newer shared code, then checks that it still works.
#
#   scripts/update-shared.sh              the newest commit blankr. has pushed
#   scripts/update-shared.sh <commit>     a particular one (full 40 characters)
#
# Leaves the change uncommitted so it can be reviewed.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
. scripts/cargo-env.sh
URL="https://github.com/sabiqsabry/blankr"

rev="${1:-$(git ls-remote "$URL" "refs/heads/$(scripts/shared.sh branch)" | cut -f1)}"
[[ $rev =~ ^[0-9a-f]{40}$ ]] || { echo "not a full commit id: $rev" >&2; exit 2; }
old="$(scripts/shared.sh rev)"
sed -i.bak "s/\(^blankr-panel = .*rev = \"\)[0-9a-f]*\"/\1$rev\"/" Cargo.toml && rm Cargo.toml.bak
cargo metadata --format-version 1 >/dev/null
shared="$(scripts/shared.sh path)"
# Build with the library versions the shared code was tested with.
cp "$shared/Cargo.lock" Cargo.lock
chmod u+w Cargo.lock
cargo metadata --format-version 1 >/dev/null
python3 "$shared/scripts/third-party-notices.py" --root "$ROOT" --name buddi
cargo clippy --all-targets --locked -- -D warnings
cargo test --locked
scripts/build-macos.sh >/dev/null
echo "Shared code moved from $old to $rev. Review, then commit Cargo.toml, Cargo.lock and THIRD_PARTY_NOTICES.md."
echo "What changed: $URL/compare/$old...$rev"
