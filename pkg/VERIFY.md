<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Verifying a pain001-sdk-rust release

Every release is built in GitHub Actions from an SSH-signed annotated tag
and carries the `.crate` archive, a CycloneDX SBOM, `SHA256SUMS`, and
SLSA Build Level 2 provenance attestations.

## 1. Verify the signed tag

```sh
git clone https://github.com/sebastienrousseau/pain001-sdk-rust
cd pain001-sdk-rust
git config gpg.ssh.allowedSignersFile KEYS.asc
git verify-tag v0.0.98
```

`KEYS.asc` is in OpenSSH `allowed-signers` format; its git history is the
trust log.

## 2. Verify the release assets and CycloneDX SBOM checksums

```sh
gh release download v0.0.98 -R sebastienrousseau/pain001-sdk-rust
sha256sum -c SHA256SUMS
```

## 3. Verify SLSA build provenance

```sh
gh attestation verify pain001-sdk-0.0.98.crate \
  -R sebastienrousseau/pain001-sdk-rust
gh attestation verify pain001-sdk-0.0.98.cdx.json \
  -R sebastienrousseau/pain001-sdk-rust
```

## 4. Test the crate archive completely offline

```sh
tar -xzf pain001-sdk-0.0.98.crate
cd pain001-sdk-0.0.98
cargo test --locked --offline --all-features
```

## 5. Verify a commit

```sh
git config gpg.ssh.allowedSignersFile KEYS.asc
git verify-commit HEAD
```

Every commit also carries a `Signed-off-by` trailer (Developer
Certificate of Origin), enforced on pull requests by `dco.yml`.
