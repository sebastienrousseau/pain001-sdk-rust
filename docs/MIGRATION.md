<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Migration guide

How to move existing Rust callers onto `pain001-sdk` and how to upgrade
across `0.0.x` releases.

## Migrating from raw `ureq` or `reqwest` HTTP calls

Services calling `pain001 serve` directly with `ureq` or `reqwest` and
`serde_json::json!` payloads usually hand-roll URL joining, bearer token
redaction, response size caps, and `422` refusal parsing.

| Raw HTTP pattern | `pain001-sdk` replacement |
| :--- | :--- |
| `POST /api/v1/ui/generate` | `client.generate(&csv, "payments.csv", MessageType::Pain00100109, None)` |
| `POST /api/v1/ui/validate` | `client.validate(&csv, "payments.csv", MessageType::Pain00100109, Some("sepa-sct"))` |
| `POST /api/v1/check` | `client.check(&xml, Some("sepa-sct"), Some("sepa"))` |
| `Authorization: Bearer <key>` | `Client::new(base_url).api_key(key)` (redacted in `Debug`) |
| Manual `422` refusal inspection | `Err(Error::Refused { response, .. })` (`validation_errors`, `scheme_violations`) |
| Manual `GET` retry with `Retry-After` | `.retry(RetryPolicy::new())` (`GET` only; `POST` is never retried) |
| Async service (`tokio`) | Call `pain001_sdk::Client` inside `tokio::task::spawn_blocking` |
| Unwrapped endpoint (async jobs) | `client.request("POST", "/api/v1/generate/async", Some(&payload))` |

### Before (raw HTTP)

```rust,ignore
let resp = ureq::post(&format!("{base_url}/api/v1/ui/generate"))
    .header("Authorization", &format!("Bearer {api_key}"))
    .send_json(serde_json::json!({
        "content": csv,
        "filename": "payments.csv",
        "message_type": "pain.001.001.09",
    }))?;
```

### After (`pain001-sdk`)

```rust,no_run
use pain001_sdk::{Client, Error, MessageType};

fn run(base_url: &str, api_key: &str, csv: &str) -> Result<String, Error> {
    let client = Client::new(base_url).api_key(api_key);
    let generated = client.generate(csv, "payments.csv", MessageType::Pain00100109, None)?;
    Ok(generated.xml.unwrap_or_default())
}
```

## Migrating from OpenAPI-generated Rust clients

OpenAPI generators produce unergonomic `Option<Box<...>>` hierarchies
and do not distinguish a `422` row/scheme refusal from a `422` request
schema error.

1. Add `pain001-sdk = "0.0.97"` in `Cargo.toml` (drop `default-features = false`
   only when talking exclusively over loopback HTTP without TLS).
2. Match `Err(Error::Refused { response, .. })` on `client.generate(...)`
   to iterate `response.validation_errors` and
   `response.scheme_violations`.
3. Match `Err(Error::Api { status, detail })` (and `error.request_errors()`
   for `422` FastAPI schema errors) for other non-2xx statuses.

## Upgrading between `0.0.x` releases

- Versions advance in `0.0.1` lockstep with the `pain001` suite.
- From `0.0.90` onwards, `cargo-semver-checks` runs in CI against the
  latest crates.io release under patch-compatible SemVer rules.
- Public response structs and enums carry `#[non_exhaustive]`, so fields
  or message types added by newer `pain001` servers are non-breaking.
- `pain001_sdk::fuzzing` and the `internals` Cargo feature are internal
  test/bench hooks, not public API.
