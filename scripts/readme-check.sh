#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Validates README.md against ~/Code/README-TEMPLATE.md (AGENTS.md 7.1-7.3):
# centred plain-text h1, exact level-2 heading order, zero unresolved
# {{UPPER_SNAKE_CASE}} tokens outside code, cloudcdn.pro logo and versioned
# demo GIF, zero raw.githubusercontent.com image URLs, and matching
# pain001-sdk = "<version>" install snippet.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
readme="${1:-README.md}"
[ -f "$readme" ] || { echo "readme-check: $readme not found" >&2; exit 1; }

version="$(sed -n 's/^version = "\([^"]*\)"$/\1/p' Cargo.toml | head -n 1)"
project="$(sed -n 's|^<h1 align="center">\([^<]*\)</h1>$|\1|p' "$readme" | head -1)"
[ -n "$project" ] || { echo "readme-check: missing <h1 align=\"center\">name</h1>" >&2; exit 1; }

expected="$(cat <<LIST
Contents
Install
Requirements
Quick Start
The $project ecosystem
Capabilities at a glance
Ecosystem comparison
Benchmarks
Features
Configuration
Examples
When not to use $project
Development
Security
Documentation
Stability guarantees
License
LIST
)"

outside_code="$(awk '/^[[:space:]]*(```|~~~)/ { fence = !fence; next } !fence' "$readme")"
actual="$(printf '%s\n' "$outside_code" | sed -n 's/^## //p')"
if [ "$actual" != "$expected" ]; then
  echo "readme-check: level-2 headings differ from README-TEMPLATE.md:" >&2
  diff <(printf '%s\n' "$expected") <(printf '%s\n' "$actual") >&2 || true
  exit 1
fi

bt="$(printf '\140')"
tokens="$(printf '%s\n' "$outside_code" | sed "s/${bt}[^${bt}]*${bt}//g" |
  grep -oE '\{\{ *[A-Z][A-Z0-9_]* *\}\}' || true)"
[ -z "$tokens" ] || { echo "readme-check: unresolved template variables: $tokens" >&2; exit 1; }

if grep -q 'raw\.githubusercontent\.com' "$readme"; then
  echo "readme-check: raw.githubusercontent.com URL forbidden in $readme (use cloudcdn.pro)" >&2
  exit 1
fi

logo="https://cloudcdn.pro/${project}/v1/logos/${project}.svg"
grep -qF "src=\"${logo}\"" "$readme" || {
  echo "readme-check: missing canonical cloudcdn.pro logo URL ${logo}" >&2
  exit 1
}

if grep -q $'\xe2\x80\x94' "$readme"; then
  echo "readme-check: em dash (U+2014) forbidden in $readme" >&2
  exit 1
fi

demo="https://cloudcdn.pro/${project}/v1/images/demo-${version}.gif"
grep -qF "src=\"${demo}\"" "$readme" || {
  echo "readme-check: missing versioned demo URL ${demo}" >&2
  exit 1
}

grep -qxF "pain001-sdk = \"${version}\"" "$readme" || {
  echo "readme-check: missing pain001-sdk = \"${version}\" install snippet" >&2
  exit 1
}

[ -f .github/demo.gif ] || { echo "readme-check: .github/demo.gif is missing" >&2; exit 1; }
echo "readme-check: $readme follows README-TEMPLATE.md ($project $version)"
