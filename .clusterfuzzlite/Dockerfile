# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# ClusterFuzzLite build image for Rust (AGENTS.md section 6.1), pinned by
# SHA-256 digest for OpenSSF Scorecard Pinned-Dependencies compliance.
FROM gcr.io/oss-fuzz-base/base-builder-rust@sha256:d00c92d66544aff1f020219c68ea9c5fabfd1dce786b4a7fefe1a3672d14ebff

COPY . $SRC/pain001-sdk-rust
WORKDIR $SRC/pain001-sdk-rust
COPY .clusterfuzzlite/build.sh $SRC/
