<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Changelog

All notable changes to this project are documented in this file. The
format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and versions advance by 0.0.1 in lockstep with the pain001 suite. The
first release was 0.0.88.

## [0.0.98] - 2026-12-11

Release 0.0.98 in lockstep with the pain001 suite. The public Rust API
is unchanged from `0.0.97`, and the vendored conformance kit is
unchanged. CI runs against the latest published `pain001` 0.0.97 server
(`ci/server-requirements.in`).

### Changed

- Version moves to `0.0.98` in `Cargo.toml`, `Cargo.lock`,
  `fuzz/Cargo.lock`, `CITATION.cff`, `SECURITY.md`, `SUPPORT.md`,
  `README.md`, `docs/index.md`, `docs/MIGRATION.md`, `docs/packaging.md`,
  `pkg/VERIFY.md`, `KEYS.asc`, `.github/ISSUE_TEMPLATE/bug_report.yml`,
  and `releases/v0.0.98.md`.
- CI's conformance server pin moves from `pain001[api]==0.0.96` to
  `pain001[api]==0.0.97` in `ci/server-requirements.in` and hash-locked
  `ci/server-requirements.txt`.
- `README.md`, `.github/demo.gif` and `scripts/readme-check.sh` enforce
  the project-specific `cloudcdn.pro/pain001-sdk-rust` logo and
  `demo-0.0.98.gif`, list all 14 ecosystem components individually, point
  the user manual to `https://sebastienrousseau.com/pain001-sdk-rust/`,
  and include the canonical author copyright line.
- CI updates `taiki-e/install-action` to 2.90.16 (Dependabot #34) and
  `.clusterfuzzlite/Dockerfile` `oss-fuzz-base/base-builder-rust` to
  digest `44ed96e` (Dependabot #33).
- `serde`, `serde_core` and `serde_derive` move from yanked `1.0.229` to
  `1.0.230` in `Cargo.toml`, `Cargo.lock` and `fuzz/Cargo.lock`.

## [0.0.97] - 2026-12-11

Release 0.0.97 in lockstep with the pain001 suite. The public Rust API
is unchanged from 0.0.96. CI runs against the latest published `pain001`
0.0.96 server (`ci/server-requirements.in`).

### Added

- Tier L3 compliance manifest (`.compliance.yml`), Unix `PREFIX`/`DESTDIR`
  install contract (`GNUmakefile`), `pkg/` distribution and SLSA
  verification guides (`pkg/README.md`, `pkg/VERIFY.md`), and
  [`docs/MIGRATION.md`](https://github.com/sebastienrousseau/pain001-sdk-rust/blob/main/docs/MIGRATION.md).
- ClusterFuzzLite PR fuzzing (`.clusterfuzzlite/` and
  `.github/workflows/cflite-pr.yml`) in `code-change` mode over
  `fuzz/fuzz_targets/{response,error}.rs`, plus `tests/fuzz_seeds.rs`
  replaying every committed seed in `fuzz/seeds/` during `make check`.
- Reproducible crate and library verification (`make reproducible` and
  `scripts/check-reproducible.sh`), a committed dependency baseline
  (`dependency-baseline.json` and `scripts/dependency-gate.py`), README
  template and install snippet checks (`scripts/readme-check.sh`), and a
  CI `.devcontainer` Docker build smoke job.

### Changed

- Version moves to `0.0.97` in `Cargo.toml`, `Cargo.lock`,
  `fuzz/Cargo.lock`, `CITATION.cff`, `SECURITY.md`, `SUPPORT.md`,
  `README.md`, `docs/index.md`, `docs/packaging.md`, `KEYS.asc`,
  `.github/ISSUE_TEMPLATE/bug_report.yml`, and `releases/v0.0.97.md`.
- `README.md` serves the visual demo GIF from `cloudcdn.pro`, adds the
  minimum-toolchain policy matrix in `## Requirements`, and links the
  family implementation plan and migration guide.

## [0.0.96] - 2026-12-08

Release 0.0.96 in lockstep with the pain001 suite. The crate's
sources are unchanged; it now requires serde_json 1.0.157. The
vendored conformance kit is unchanged: core's `conformance/` is
identical between 0.0.95 and 0.0.96. CI runs against the pain001
0.0.96 server, pinned in `ci/server-requirements.in`.

### Added

- Suite Consistency (`.github/workflows/suite-consistency.yml`), the
  workflow every other pain001 family repository already carries. It
  runs the core's ecosystem check, pinned at `54a865e` (the pain001
  0.0.96 release), daily and on dispatch, and fails when a family
  publication (signed release, checksums, registry package, image or
  website) is missing or disagrees with the suite version. Rendered by
  pain001's `scripts/render_ecosystem_workflows.py`, not edited here.

### Fixed

- `scripts/release_notes.py check` reads the version from `Cargo.toml`.
  It read `pyproject.toml`, which a Rust repository does not have, and
  failed with `FileNotFoundError`. The release workflow's `publish`
  step takes the version from the tag and was not affected.
  `make versions` (and so CI) now runs `check`, so it cannot break
  unnoticed again.

### Changed

- `KEYS.asc` trusts the maintainer's second Secretive key on
  rousseau-mbp-m1 (SHA256:E8VFg7zU...), as pain001.com's
  `.github/allowed_signers` does. Without it, a tag signed with that
  key fails the release workflow's tag check ("No principal
  matched"), as pain001-sdk-go's v0.0.96 release did.
- The version moves to 0.0.96 in `Cargo.toml`, both lockfiles,
  `CITATION.cff`, the `SECURITY.md` and `SUPPORT.md` support tables, the
  README and manual install snippets, the bug report form, the
  `KEYS.asc` example and the packaging guide's commands.
- CI's conformance server moves to pain001[api]==0.0.96; its lock also
  moves uvicorn 0.54.0 to 0.56.0, since core 0.0.96's `api` extra
  requires `uvicorn >= 0.55.0`.
- CI takes taiki-e/install-action 2.90.13 and actions/setup-node 7.2.0
  (Dependabot #29).

### Security

- serde_json, a runtime dependency, moves 1.0.154 to 1.0.157 in both
  lockfiles, fixing RUSTSEC-2026-0649 (RawValue from a map skipped JSON
  validation), RUSTSEC-2026-0650 (stack overflow parsing untrusted
  input) and RUSTSEC-2026-0659 (non-UTF-8 error message for a `bool`
  map key). The client parses server responses into `serde_json::Value`,
  so RUSTSEC-2026-0650 reached it; it uses neither `RawValue` nor `bool`
  map keys. `Cargo.toml` requires `serde_json = "1.0.157"`, so no
  affected release resolves for users of the crate either.

## [0.0.95] - 2026-12-06

Release 0.0.95 in lockstep with the pain001 suite. Nothing changed in
this crate beyond the version. The vendored conformance kit is
unchanged: core's `conformance/` is identical between 0.0.94 and
0.0.95. CI runs against the pain001 0.0.95 server, pinned in
`ci/server-requirements.in`.

### Changed

- The version moves to 0.0.95 in `Cargo.toml`, both lockfiles,
  `CITATION.cff`, the `SECURITY.md` and `SUPPORT.md` support tables, the
  README and manual install snippets, the bug report form, the
  `KEYS.asc` example and the packaging guide's commands.

## [0.0.94] - 2026-12-05

Release 0.0.94 in lockstep with the pain001 suite. Nothing changed in
this crate beyond the version. The vendored conformance kit is
unchanged: core's `conformance/` is identical between 0.0.93 and
0.0.94. CI runs against the pain001 0.0.94 server, pinned in
`ci/server-requirements.in`.

### Changed

- The version moves to 0.0.94 in `Cargo.toml`, both lockfiles,
  `CITATION.cff`, the `SECURITY.md` and `SUPPORT.md` support tables, the
  README and manual install snippets, the bug report form, the
  `KEYS.asc` example and the packaging guide's commands.

## [0.0.93] - 2026-12-04

Release 0.0.93 in lockstep with the pain001 suite. The vendored
conformance kit is unchanged: core's `conformance/` is identical between
0.0.92 and 0.0.93. CI runs against the pain001 0.0.93 server, pinned in
`ci/server-requirements.in`.

### Changed

- `KEYS.asc` trusts a third maintainer signing key,
  `SHA256:YW6A305mrqvkDIkp1SY4E3K3kUlgnQx3vm3pSoYfu/0`
  (ECDSA P-256, held in Secretive on rousseau-mb-neo). It signed the
  v0.0.92 tag but was not in the key list at that commit, so
  `git verify-tag v0.0.92` fails against the `KEYS.asc` the tag points
  at and succeeds against this one.
- The version moves to 0.0.93 in `Cargo.toml`, both lockfiles,
  `CITATION.cff`, the `SECURITY.md` and `SUPPORT.md` support tables, the
  README and manual install snippets, the bug report form, the
  `KEYS.asc` example and the packaging guide's commands.

## [0.0.92] - 2026-12-03

Release 0.0.92 in lockstep with the pain001 suite. The vendored
conformance kit is unchanged: core's `conformance/` is identical between
0.0.91 and 0.0.92. CI runs against the pain001 0.0.92 server, pinned in
`ci/server-requirements.in`.

### Changed

- CI actions: `taiki-e/install-action` 2.90.11 and
  `github/codeql-action` 4.39.5, each pinned by commit SHA.
- The version moves to 0.0.92 in `Cargo.toml`, both lockfiles,
  `CITATION.cff`, the `SECURITY.md` and `SUPPORT.md` support tables, the
  README and manual install snippets, the bug report form, the
  `KEYS.asc` example and the packaging guide's commands.

## [0.0.91] - 2026-11-25

In lockstep with pain001 0.0.91. The vendored conformance kit is
unchanged: core's `conformance/` is identical between 0.0.90 and 0.0.91.
CI runs against the pain001 0.0.91 server, pinned in
`ci/server-requirements.in`.

### Changed

- CI actions: `taiki-e/install-action` 2.90.6, `github/codeql-action`
  4.39.4 and `ossf/scorecard-action` 2.6.0, each pinned by commit SHA.
- The devcontainer's `devcontainers/rust:1-bookworm` base image moves to
  its current digest.
- The version moves to 0.0.91 in `Cargo.toml`, both lockfiles,
  `CITATION.cff`, the `SECURITY.md` and `SUPPORT.md` support tables, the
  README and manual install snippets, the bug report form, the
  `KEYS.asc` example and the packaging guide's commands.

### Security

- The manual builds with mkdocs-material 9.8.2, which fixes
  GHSA-wxw8-4jgj-q85j in its privacy plugin, and pymdown-extensions
  13.1.2; `docs/requirements.in` now requires pymdown-extensions
  `>=13.1.1`.

## [0.0.90] - 2026-11-16

In lockstep with pain001 0.0.90.

### Changed

- CI tests against pain001 0.0.90 (`ci/server-requirements.in`), which
  fixes a race in core's `lazy_module` that made a freshly started
  `pain001 serve` answer its first parallel requests with HTTP 500.
  The vendored conformance kit is unchanged: core's `conformance/` is
  identical between 0.0.88 and 0.0.90.
- The version moves to 0.0.90 in `Cargo.toml`, both lockfiles,
  `CITATION.cff`, the `SECURITY.md` and `SUPPORT.md` support tables, the
  README and manual install snippets, the bug report form, the
  `KEYS.asc` example and the packaging guide's commands.

### Fixed

- `make api-check` runs cargo-semver-checks with `--release-type patch`.
  Between 0.0.x versions it counted every bump as major and skipped all
  260 checks while reporting success; it now runs 229 checks against the
  newest crates.io release, and fails if a run checks nothing.

## [0.0.89] - 2026-11-16

In lockstep with pain001 0.0.89.

### Changed

- CI tests against pain001 0.0.89, the release this SDK ships with
  (`ci/server-requirements.in`). The vendored conformance kit is
  unchanged: core's 0.0.89 kit is byte-identical to 0.0.88's.
- The version moves to 0.0.89 in `Cargo.toml`, both lockfiles,
  `CITATION.cff`, the `SECURITY.md` and `SUPPORT.md` support tables, the
  README and manual install snippets, the bug report form, the
  `KEYS.asc` example and the packaging guide's commands.
- `ureq` moves to 3.5.2 (was 3.5.1) in `Cargo.lock`, matching
  `fuzz/Cargo.lock`. The `Cargo.toml` requirement is unchanged.

### Fixed

- The README, roadmap, development guide, Makefile and CI step name no
  longer say that 0.0.88 is still to be published or that crates.io has
  no release to check the API against; 0.0.88 shipped on 2026-11-14.

## [0.0.88] - 2026-11-14

### Changed

- CI tests against pain001 0.0.88, the release this SDK ships with
  (`ci/server-requirements.in`).
- The README follows the suite's template in full: crates.io and docs.rs
  badges, the complete family table, the shared ecosystem comparison,
  measured benchmarks, the example index, and the four documentation
  links.
- The version moves to 0.0.88 in `Cargo.toml`, both lockfiles,
  `CITATION.cff`, the `SECURITY.md` support table, the bug report form
  and the `KEYS.asc` example. No 0.0.87 was tagged, so 0.0.88 is this
  crate's first release, at the suite's version.
- The test-only `sha2` dependency moves to 0.11.0 (was 0.10.9). The
  kit checksum test hex-encodes the digest itself, since 0.11's output
  type has no `LowerHex`. 0.11.0 is the newest release within the 1.85
  MSRV (0.11.1 needs Rust 1.88), so Dependabot skips 0.11.1 and later
  until the floor rises. The runtime dependencies and the MSRV are
  unchanged.

### Added

- Documentation: `DEVELOPMENT.md` (toolchain, every CI gate and its
  local command, test layout, release model, the settings the maintainer
  creates), `GOVERNANCE.md`, and in `docs/` the architecture, ADRs 1 to 5,
  the ecosystem comparison with evidence links, the benchmarks with their
  environment, the roadmap and a packaging guide.
- A user manual: MkDocs Material from `docs/` with the root documents
  included, the rustdoc API reference under `/api/`, built strict with an
  offline link check and the author footer checked on every page
  (`make manual`, `scripts/build-manual.sh`), deployed to GitHub Pages
  by the Manual workflow once the maintainer enables Pages.
- `.editorconfig`, `.pre-commit-config.yaml` (local hooks: fmt, clippy,
  complexity, versions, codespell, markdownlint, REUSE) and a
  `.devcontainer/` whose image, pinned by digest and tracked by
  Dependabot, carries the tools `make check` needs at CI's versions.
- REUSE compliance: `REUSE.toml` gives every file its copyright and
  `Apache-2.0 OR MIT`, `LICENSES/` holds both texts, and the docs-lint
  workflow runs `reuse lint` and codespell (`.codespellrc`) beside
  markdownlint; `make docs-lint` runs all three.
- `scripts/complexity-gate.py` (`make complexity`, part of `make check`,
  and a CI job): every tracked `.rs` file is held to cyclomatic 10,
  cognitive 15, Halstead difficulty 30 and 60 lines per function, and
  500 lines per file, measured with rust-code-analysis-cli 0.0.25,
  against a committed baseline that is empty because nothing is over.
- Publishing to crates.io as `pain001-sdk`: `Cargo.toml` now says
  `publish = ["crates-io"]` (was `publish = false`), and
  `.github/workflows/release.yml` releases a `v<version>` tag: version
  check, `cargo package`, a CycloneDX SBOM, `SHA256SUMS` and build
  provenance attestations, a GitHub release titled
  `pain001-sdk-rust <version>` with notes composed by the suite's
  `scripts/release_notes.py` (vendored from core) from
  `releases/v<version>.md`, then `cargo publish` through trusted
  publishing in the `release` environment. A manual run is a dry run,
  and a re-run replaces assets and tolerates a version already
  published. See `docs/adr/0005-publish-to-crates-io.md`.
- `scripts/verify-release-versions` (`make versions`, part of
  `make check` and CI): fails when a lockfile, `CITATION.cff`, the
  `SECURITY.md` or `SUPPORT.md` table, the README install snippet, the
  bug report form or the `KEYS.asc` example disagrees with `Cargo.toml`,
  or, with `--tag`, when the tag names another version.
- `scripts/check-package.sh` (`make package-check`) fails when the crate
  package would ship a demo, fuzz, docs, scripts or CI file, and
  `scripts/api-check.sh` (`make api-check`) runs cargo-semver-checks
  against the newest crates.io release, a no-op until the first one.
- `SUPPORT.md`: where to ask, the supported versions, what to expect.
- `make regression` (`scripts/regression.sh`): installs the pinned
  server into a temporary venv unless `PAIN001_SERVER` names one, starts
  it on a free loopback port with a random API key, runs `make check`,
  `make conformance` (kit, typed tests, every example) and the benchmark
  smoke run, and stops the server and removes the venv even on failure.
- Benchmarks of every public method with criterion 0.7 (a
  dev-dependency; 0.8 needs Rust 1.86, above the floor):
  `benches/client.rs` times the client-side cost with no network,
  encoding each request body and decoding each response from the kit's
  fixtures and the responses in `benches/responses/` (recorded from
  pain001 0.0.87 by `scripts/record-bench-responses.sh`), and
  `benches/roundtrip.rs` times a loopback round trip per method against
  `PAIN001_BASE_URL`, skipped without it. `make bench` runs them,
  `make bench-smoke` runs each once, and CI smoke-runs both on every
  pull request. The client-side bench reaches the encoding and decoding
  through `pain001_sdk::fuzzing`, now also compiled with the new
  `internals` feature, which is not public API.
- One runnable example per method in `examples/`: `health`, `validate`,
  `generate`, `check`, `faces`, `project_face`, `request` (the raw call),
  `errors` (`Error::Api` with a string and an array `detail`,
  `Error::Refused`, `Error::Transport`, and `Error::Decode` for a
  document-less success), `timeout`, `api_key` and `retry`, beside
  `basic`. Each exits non-zero when the server does not answer as it
  expects. `make examples` runs them all, `make conformance` now runs
  them after the kit, and CI's conformance job does so against a server
  started with a throwaway `PAIN001_API_KEY`, which the live tests now
  send when it is set.
- `RetryPolicy`, opt-in through `Client::retry`: `GET` calls (`health`,
  `faces`, `request` with `"GET"`) are tried again after a transport
  error or an HTTP `429` or `503`, up to 3 attempts by default, with
  exponential backoff and jitter (200 ms base, 5 s maximum). A
  `Retry-After` in seconds or as an HTTP date is waited exactly, and one
  longer than the maximum ends the retries. `POST` calls are never
  retried. Without a policy every call makes one attempt, as before.
  See `docs/adr/0004-opt-in-retries.md`.
- Every request sends `User-Agent: pain001-sdk-rust/<version>`, so a
  server's access log shows which client and release made a call; it
  used to be ureq's default. `VERSION` and `USER_AGENT` are exported,
  both derived from `Cargo.toml`.
- A README demo, `.github/demo.gif`, rendered by `make demo` from
  `.github/demo.tape`: `cargo run --example basic` against a
  `pain001 serve` on 127.0.0.1, then the head of the generated file. The
  server comes from `PAIN001_SERVER` or `PATH`; the GIF and tape are
  excluded from the package.
- `Client`, a blocking client for the pain001 REST API on `ureq`, with
  `.api_key(..)` (sent as a bearer token) and `.timeout(..)` (30 seconds
  by default).
- One typed method per endpoint: `health`, `validate`, `generate`,
  `check`, `faces` and `project_face`, plus the low-level `request`.
- `MessageType` with the 13 message types of the server's OpenAPI enum;
  methods also accept any string.
- `Error` with `Api { status, detail }`, `Transport` and `Decode`, and
  `Error::request_errors()` for a `422`'s FastAPI `detail` items.
- `Error::Refused { status, response }` and `Error::refusal()`: pain001
  0.0.87 answers a refused generation (rows that fail validation or a
  scheme rule) with HTTP `422` instead of `200`, and `generate` now
  returns the decoded `GenerateResponse` with its typed
  `validation_errors` and `scheme_violations`, so the findings are not
  lost in a raw `detail`. `Error::status()` still reports `422`, and an
  `Ok` from `generate` always carries the XML.
- `RowError` (`field`, `message`, `value`) for row errors. The 0.0.85
  OpenAPI document names FastAPI's request-error schema for these lists
  through a name collision; the type follows what the server sends.
- The conformance kit from pain001 core, vendored in `conformance/` with
  its SHA-256 sums pinned in `conformance/SHA256SUMS`: kit version 2
  from core 0.0.87, 14 cases, adding the `422` generate refusals (bad
  rows and a UK CHAPS scheme breach) and the bad-LEI and CHAPS purpose
  validation cases with their fixtures.
- `tests/conformance.rs`, a port of core's reference runner that sends
  every kit case through `request()`, and `tests/typed.rs`, one test per
  method; both run against `PAIN001_BASE_URL` and skip without it.
- `examples/basic.rs`: generate and check a pain.001.001.09 file.
- CI on stable and on Rust 1.85.0, cargo-deny, the conformance job
  against `pain001 serve` 0.0.86 from hash-pinned requirements, the DCO
  check and Markdown lint.
- A coverage gate: `make coverage` (part of `make check`) and the CI
  `coverage` job run cargo-llvm-cov and fail below 100% of lines or
  regions in `src/`, the `cfg(fuzzing)` decoding module included. There
  are no exclusions.
- Fuzzing with cargo-fuzz in `fuzz/`, a crate of its own: the
  `response` target decodes any 2xx body as every typed call's
  response, and the `error` target maps any status and body to the
  error a call returns, both checking the documented contracts (only
  `Error::Decode` for a 2xx, the documented `detail` for `Error::Api`,
  `Error::Refused` only for a refusal body). They reach the decoding
  path through `pain001_sdk::fuzzing`, which exists only under
  `cfg(fuzzing)` and is not public API. A pull request runs each target
  for 30 seconds from the seeds in `fuzz/seeds/`.

### Fixed

- `generate` returns `Error::Decode` for a 2xx reply that lacks
  `success: true` or the XML, so an `Ok` always carries the document as
  the README says; it used to return the `GenerateResponse` with
  `xml: None`. A `422` whose body has `success: false` but also carries
  `xml` stays `Error::Api` instead of becoming `Error::Refused`, whose
  response is documented to have no XML. pain001 0.0.87 sends neither
  shape; adding the fuzz targets showed that the client enforced
  neither promise.
