#!/usr/bin/env bash
set -euo pipefail
patchdir=$(cd "$(dirname "$0")/../patches" && pwd)
cd "${1:?expected upstream checkout}"
git diff --quiet HEAD -- || { echo 'Expected a clean source tree' >&2; exit 1; }
git apply --check "$patchdir"/*.patch
git apply "$patchdir"/*.patch
git diff --check
