#!/bin/bash
# SDK-free presentation checks only. No installation, network, persistence or live data.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/Design/MerchCartConfirmationPolicy.swift' \
  'Skydown App/Utilities/Design/SkydownLottiePlaybackPolicy.swift' \
  scripts/tests/merch-cart-confirmation-policy.swift -o "$test_output/merch-cart-confirmation-policy-checks"
"$test_output/merch-cart-confirmation-policy-checks"
