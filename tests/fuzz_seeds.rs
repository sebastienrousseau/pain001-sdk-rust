// SPDX-License-Identifier: Apache-2.0 OR MIT
//! Replays the committed fuzz seed corpus (`fuzz/seeds/{response,error}`)
//! during `cargo test --all-features` (`make check`), so regressions fail
//! without `cargo-fuzz` installed (AGENTS.md section 6.1). Inside an
//! unpacked `.crate` tarball `fuzz/` is intentionally excluded, so the
//! replay returns early when `fuzz/Cargo.toml` is absent.
#![cfg(feature = "internals")]

use std::fs;
use std::path::Path;

use pain001_sdk::fuzzing::{decode, generate, parse_body};
use pain001_sdk::{CheckResponse, FaceInfo, FaceResponse, HealthResponse, ValidationResponse};

fn replay_response_seed(text: &str) {
    let _ = parse_body(text);
    let _ = decode::<HealthResponse>(200, text);
    let _ = decode::<ValidationResponse>(200, text);
    let _ = decode::<CheckResponse>(200, text);
    let _ = decode::<Vec<FaceInfo>>(200, text);
    let _ = decode::<FaceResponse>(200, text);
    if let Ok(ok) = generate(200, text) {
        assert!(ok.success && ok.xml.is_some());
    }
}

fn replay_error_seed(text: &str) {
    let Some((head, body)) = text.split_once('\n') else {
        return;
    };
    let Ok(status) = head.trim().parse::<u16>() else {
        return;
    };
    if (200..300).contains(&status) || !(100..=999).contains(&status) {
        return;
    }
    let err = decode::<HealthResponse>(status, body).expect_err("non-2xx");
    assert_eq!(err.status(), Some(status));
    let gen_err = generate(status, body).expect_err("non-2xx");
    assert_eq!(gen_err.status(), Some(status));
}

fn read_dir_texts(dir: &Path) -> Vec<String> {
    let mut out = Vec::new();
    for entry in fs::read_dir(dir).expect("read seed dir") {
        let path = entry.expect("entry").path();
        if path.is_file() {
            out.push(fs::read_to_string(path).expect("utf-8 seed"));
        }
    }
    out
}

#[test]
fn committed_fuzz_seeds_replay_cleanly() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("fuzz/Cargo.toml").is_file() {
        return;
    }
    let responses = read_dir_texts(&root.join("fuzz/seeds/response"));
    let errors = read_dir_texts(&root.join("fuzz/seeds/error"));
    assert!(!responses.is_empty() && !errors.is_empty());
    for seed in &responses {
        replay_response_seed(seed);
    }
    for seed in &errors {
        replay_error_seed(seed);
    }
}
