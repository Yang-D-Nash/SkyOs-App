#!/bin/bash
# Actual Foundation-only coordinator, memory pause callbacks only.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/Audio/SkydownMediaPlaybackCoordinator.swift' \
  'Skydown App/Utilities/Audio/MediaForegroundLifecycle.swift' \
  scripts/tests/media-foreground-coordinator.swift \
  -o "$test_output/media-foreground-coordinator-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/media-foreground-coordinator-checks" | tee "$test_output/results.log"
