<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Roadmap

Direction, not commitments. The suite releases in lockstep, one `0.0.1`
step at a time; this crate follows core's method surface.

## 0.0.96 (released 2026-12-08)

- In lockstep with pain001 0.0.96: CI tests against it, and the
  vendored conformance kit matches its `conformance/`.
- serde_json 1.0.157 or later, clearing three RustSec advisories.
- Suite Consistency runs the core's ecosystem check daily.

## 0.0.95 (released 2026-12-06)

- In lockstep with pain001 0.0.95: CI tests against it, and the
  vendored conformance kit matches its `conformance/`.

## 0.0.94 (released 2026-12-05)

- In lockstep with pain001 0.0.94: CI tests against it, and the
  vendored conformance kit matches its `conformance/`.

## 0.0.93 (released 2026-12-04)

- In lockstep with pain001 0.0.93: CI tests against it, and the
  vendored conformance kit matches its `conformance/`.
- `KEYS.asc` trusts the key that signed the v0.0.92 tag.

## 0.0.92 (released 2026-12-03)

- In lockstep with pain001 0.0.92: CI tests against it, and the
  vendored conformance kit matches its `conformance/`.
- CodeQL runs with `github/codeql-action` 4.39.5.

## 0.0.91 (released 2026-11-25)

- In lockstep with pain001 0.0.91: CI tests against it, and the
  vendored conformance kit matches its `conformance/`.
- The manual builds with mkdocs-material 9.8.2 (GHSA-wxw8-4jgj-q85j).

## 0.0.90 (released 2026-11-16)

- In lockstep with pain001 0.0.90: CI tests against it, a server that
  no longer answers its first parallel requests with HTTP 500.

## 0.0.89 (released 2026-11-16)

- In lockstep with pain001 0.0.89: CI ran the conformance kit against
  it. cargo-semver-checks ran against 0.0.88 from crates.io on every
  pull request, but skipped every check between 0.0.x versions; 0.0.90
  makes the checks run.

## 0.0.88

- First release on crates.io, with the API reference on docs.rs.
- Opt-in `RetryPolicy` for `GET` calls.
- An example and a benchmark for every method; 100% line and region
  coverage, complexity ceilings, REUSE and the rendered manual enforced
  in CI.

## Next

- Wrap the asynchronous job endpoints (`POST /api/v1/generate` with
  server-side paths and job polling), today reachable through `request`,
  when core declares them stable for clients.
- Follow every change to core's conformance kit in the same suite
  release.

## Not planned

- An async client: the crate stays runtime-free; an async caller uses a
  blocking task ([ADR 2](adr/0002-runtime-dependencies.md)).
- Payment logic in Rust: the server is the engine
  ([ADR 1](adr/0001-thin-client-over-the-server.md)).
- Retrying a `POST` ([ADR 4](adr/0004-opt-in-retries.md)).
