#!/bin/bash
# Actual scoped intro owner, global coordinator and notification adapter; no native media/session creation.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/Audio/SkydownMediaPlaybackCoordinator.swift' \
  'Skydown App/Services/Music/NativeAudioInterruptionObservation.swift' \
  'Skydown App/Services/App/IntroPlaybackOwnership.swift' \
  scripts/tests/fixtures/NativeVideoMemoryTransport.swift \
  scripts/tests/intro-playback-ownership.swift \
  -o "$test_output/intro-ownership-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/intro-ownership-checks" | tee "$test_output/results.log"
