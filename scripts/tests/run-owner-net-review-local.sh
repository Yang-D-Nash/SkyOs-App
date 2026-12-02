#!/bin/bash
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an SSD evidence directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/swift-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/swift-cache" \
  'Skydown App/Models/Settings/OwnerNetReview.swift' 'Skydown App/ViewModels/Settings/OwnerNetReviewStore.swift' \
  'Skydown App/Services/Payments/OwnerNetReviewGateway.swift' scripts/tests/owner-net-review.swift -o "$test_output/owner-net-review-checks"
"$test_output/owner-net-review-checks" scripts/tests/fixtures/owner-net-review.json
