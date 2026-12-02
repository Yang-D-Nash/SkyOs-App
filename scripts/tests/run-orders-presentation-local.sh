#!/bin/bash
# Actual viewport policy and fictional IDs only. No native UI, accounts, order or network IO.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Order/OrdersPresentationState.swift' scripts/tests/orders-presentation.swift \
  -o "$test_output/orders-presentation-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/orders-presentation-checks" scripts/tests/fixtures/orders-presentation.json | tee "$test_output/results.log"
