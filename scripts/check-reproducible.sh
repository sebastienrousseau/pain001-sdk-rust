#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Verifies reproducible builds (C5.L3): packages the .crate release
# archive and the git source archive twice into separate target
# directories under a fixed SOURCE_DATE_EPOCH, failing if any SHA-256
# digest differs.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-$(git log -1 --format=%ct HEAD)}"
export TZ=UTC
export LC_ALL=C

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

version="$(sed -n 's/^version = "\([^"]*\)"$/\1/p' Cargo.toml | head -n 1)"
work="$(mktemp -d "${TMPDIR:-/tmp}/pain001-rust-repro.XXXXXX")"
trap 'rm -rf "$work"' EXIT

offline_flag=()
if [ "${CARGO_NET_OFFLINE:-}" = "true" ]; then
  offline_flag=(--offline)
fi

for slot in a b; do
  mkdir -p "$work/$slot"
  cargo package --locked --no-verify --allow-dirty -q --target-dir "$work/target-$slot" "${offline_flag[@]}"
  git archive --format=tar.gz --prefix="pain001-sdk-rust-${version}/" -o "$work/$slot/src.tar.gz" HEAD
done

crate_a="$(sha256_of "$work/target-a/package/pain001-sdk-${version}.crate")"
crate_b="$(sha256_of "$work/target-b/package/pain001-sdk-${version}.crate")"
src_a="$(sha256_of "$work/a/src.tar.gz")"
src_b="$(sha256_of "$work/b/src.tar.gz")"

[ "$crate_a" = "$crate_b" ] || { echo "reproducible: .crate archive hash mismatch ($crate_a vs $crate_b)" >&2; exit 1; }
[ "$src_a" = "$src_b" ] || { echo "reproducible: source archive hash mismatch ($src_a vs $src_b)" >&2; exit 1; }

echo "reproducible: identical SHA-256 across two builds (SOURCE_DATE_EPOCH=$SOURCE_DATE_EPOCH)"
echo "  crate:   $crate_a"
echo "  archive: $src_a"
