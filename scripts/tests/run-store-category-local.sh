#!/bin/bash
# Production pure contracts/store with a memory transport. Never starts a Firebase SDK.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/swift-cache"
xcrun swiftc -module-cache-path "$test_output/swift-cache" -parse-as-library \
  'Skydown App/Models/Settings/StoreProductConfiguration.swift' \
  'Skydown App/Models/Settings/StoreProductConfigurationMutation.swift' \
  'Skydown App/Models/Merchandise/CategoryReferenceSummary.swift' \
  'Skydown App/ViewModels/Settings/StoreProductConfigurationStore.swift' \
  scripts/tests/store-product-category-local.swift -o "$test_output/store-checks"
"$test_output/store-checks"
