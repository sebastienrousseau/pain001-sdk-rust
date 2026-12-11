#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Builds the cargo-fuzz targets in fuzz/ for ClusterFuzzLite (AGENTS.md 6.1)
# and packages their committed seed corpora as <target>_seed_corpus.zip.
set -euo pipefail

cd "${SRC:?}/pain001-sdk-rust"
: "${OUT:?}"

cargo fuzz build -O

triple="$(rustc -vV | sed -n 's/^host: //p')"
for target in response error; do
  cp "fuzz/target/${triple}/release/${target}" "${OUT}/"
  if [[ -d "fuzz/seeds/${target}" ]]; then
    (cd "fuzz/seeds/${target}" && zip -q "${OUT}/${target}_seed_corpus.zip" ./*)
  fi
done
