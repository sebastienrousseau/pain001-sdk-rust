<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# pkg/

Distribution channels for `pain001-sdk-rust` (`pain001-sdk` on
crates.io), one entry per format.

| Format | Status | Where |
| :--- | :--- | :--- |
| crates.io (`pain001-sdk`) | Shipped on every signed tag `v<version>` via OIDC trusted publishing | `.github/workflows/release.yml`, [ADR 5](../docs/adr/0005-publish-to-crates-io.md) |
| docs.rs (`pain001-sdk`) | Rendered automatically by docs.rs from each published crate | `Cargo.toml` |
| GitHub release (`.crate`, CycloneDX SBOM, `SHA256SUMS`, SLSA Build Level 2 provenance) | Shipped on every signed tag `v<version>` | `.github/workflows/release.yml` |
| Static binaries (`x86_64-unknown-linux-musl`, `aarch64-unknown-linux-musl`) | Pure Rust (`rustls` TLS, `#![forbid(unsafe_code)]`, no OpenSSL or C dependency): links cleanly into `musl` static binaries when compiled by consumers; ships no standalone executable because this is a library crate | `Cargo.toml` |
| Container image | Not published: this repository is a library crate, not a daemon; `.devcontainer/Dockerfile` and `.clusterfuzzlite/Dockerfile` are development and fuzzing images only | [docs/packaging.md](../docs/packaging.md) |
| deb, rpm, Homebrew, AUR, Nix, Repology | Not packaged standalone: distributions vendor or package library crates from crates.io as build dependencies of downstream binaries, so Repology does not track a standalone package | [docs/packaging.md](../docs/packaging.md) |
| Shell completions and manpage | Not applicable: no `[[bin]]` CLI target exists in this crate | `GNUmakefile` |

- [VERIFY.md](VERIFY.md): how to verify a signed tag, `.crate` archive, CycloneDX SBOM, SLSA provenance attestation, and commit.
- [docs/packaging.md](../docs/packaging.md): notes for distribution maintainers (licence grant, Rust 1.85 floor, locked dependencies, offline tests, reproducible builds).
