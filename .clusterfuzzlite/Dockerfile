# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# ClusterFuzzLite build image for Rust (AGENTS.md section 6.1), pinned by
# SHA-256 digest for OpenSSF Scorecard Pinned-Dependencies compliance.
FROM gcr.io/oss-fuzz-base/base-builder-rust@sha256:5c525c956402dbbef44910f1c8a48e44927ef949048fc03070bc8346e76e3e0c

COPY . $SRC/pain001-sdk-rust
WORKDIR $SRC/pain001-sdk-rust
COPY .clusterfuzzlite/build.sh $SRC/
