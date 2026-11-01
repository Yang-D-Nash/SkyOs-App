#!/bin/bash
# Production SDK-free presentation policies only. No app, providers or live operations.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/Design/SkydownActionPhase.swift' scripts/tests/action-phase.swift \
  -o "$test_output/action-phase-checks"
"$test_output/action-phase-checks"
xcrun swiftc -swift-version 5 -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/MusicCatalogEntryDecision.swift' scripts/tests/music-entry-decision.swift \
  -o "$test_output/music-entry-checks"
"$test_output/music-entry-checks"
