#!/bin/bash
# Actual UI admission policy and synthetic vectors. No UI, Firebase, payment or model IO.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/CartItem/CartReviewSubmissionState.swift' \
  'Skydown App/Models/CartItem/CartReviewSourceSnapshot.swift' scripts/tests/cart-review-submission.swift \
  -o "$test_output/cart-review-submission-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/cart-review-submission-checks" scripts/tests/fixtures/cart-review-submission.json | tee "$test_output/results.log"
