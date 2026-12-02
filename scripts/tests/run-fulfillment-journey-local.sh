#!/bin/bash
# Supplied status values only. No order, network, purchase or notification IO.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Order/FulfillmentJourneyPresentation.swift' scripts/tests/fulfillment-journey.swift \
  -o "$test_output/fulfillment-journey-checks"
"$test_output/fulfillment-journey-checks"
