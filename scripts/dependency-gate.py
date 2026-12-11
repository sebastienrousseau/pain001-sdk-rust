#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Hold third-party dependencies to dependency-baseline.json (AGENTS.md section 11).

Counts four dependency surfaces:
- cargo:   every third-party registry/git package in Cargo.lock and fuzz/Cargo.lock
- actions: every GitHub Action referenced by `uses:` under .github/
- images:  every container base image in Dockerfiles and .devcontainer/
- tools:   every tool installed by CI, Makefile or pre-commit
"""

from __future__ import annotations

import json
import pathlib
import re
import sys
import tomllib

ROOT = pathlib.Path(__file__).resolve().parent.parent
BASELINE = ROOT / "dependency-baseline.json"

USES = re.compile(r"^\s*(?:-\s*)?uses:\s*([^@\s#]+)", re.M)
FROM = re.compile(r"^\s*FROM\s+(?:--\S+\s+)*([^\s@:]+)", re.M)
IMAGE = re.compile(r'"image"\s*:\s*"([^"@:]+)')
TOOL = re.compile(r"^\s*tool:\s*(.+)$", re.M)
CARGO_INSTALL = re.compile(r"cargo\s+install\s+(?:--\S+\s+)*([A-Za-z0-9_-]+)")
NPX = re.compile(r"npx\s+(?:--yes\s+|-y\s+)?(@?[A-Za-z0-9_./-]+)")
HOOK_REPO = re.compile(r"^\s*-\s*repo:\s*(\S+)", re.M)


def read(path: pathlib.Path) -> str:
    return path.read_text(encoding="utf-8") if path.is_file() else ""


def unversioned(name: str) -> str:
    name = name.split("==")[0]
    at = name.find("@", 1)
    return name[:at] if at > 0 else name


def cargo_packages() -> set[str]:
    names: set[str] = set()
    for rel in ("Cargo.lock", "fuzz/Cargo.lock"):
        lock = tomllib.loads(read(ROOT / rel))
        names.update(p["name"] for p in lock.get("package", []) if "source" in p)
    return names


def current() -> dict[str, set[str]]:
    ci_paths = sorted((ROOT / ".github").rglob("*.y*ml"))
    actions = {
        m
        for path in ci_paths
        for m in USES.findall(read(path))
        if not m.startswith("./")
    }
    images = set(IMAGE.findall(read(ROOT / ".devcontainer" / "devcontainer.json")))
    for dockerfile in ROOT.rglob("Dockerfile*"):
        if "target" not in dockerfile.parts and ".git" not in dockerfile.parts:
            images.update(FROM.findall(read(dockerfile)))

    tools: set[str] = set()
    for path in ci_paths:
        text = read(path)
        for line in TOOL.findall(text):
            tools.update(unversioned(t.strip()) for t in line.split(","))
        tools.update(unversioned(m) for m in NPX.findall(text))
        tools.update(unversioned(m) for m in CARGO_INSTALL.findall(text))
    for name in ("Makefile", "GNUmakefile"):
        tools.update(unversioned(m) for m in CARGO_INSTALL.findall(read(ROOT / name)))
    tools.update(HOOK_REPO.findall(read(ROOT / ".pre-commit-config.yaml")))
    return {
        "cargo": cargo_packages(),
        "actions": actions,
        "images": images,
        "tools": {t for t in tools if t},
    }


def main(argv: list[str]) -> int:
    now = current()
    if "--update" in argv:
        data = {k: sorted(v) for k, v in sorted(now.items())}
        BASELINE.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
        print("dependency-gate: wrote dependency-baseline.json")
        return 0

    base = json.loads(read(BASELINE) or "{}")
    added = [
        f"{k}: {n}"
        for k in sorted(now)
        for n in sorted(now[k] - set(base.get(k, [])))
    ]
    if added:
        for item in added:
            print(f"dependency-gate: unapproved addition -> {item}", file=sys.stderr)
        return 1
    shrunk = sum(len(set(base.get(k, [])) - now[k]) for k in now)
    counts = ", ".join(f"{k}={len(v)}" for k, v in sorted(now.items()))
    note = f" ({shrunk} fewer than baseline; run --update)" if shrunk else ""
    print(f"dependency-gate: within baseline ({counts}){note}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
