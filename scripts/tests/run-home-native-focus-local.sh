#!/bin/bash
# Actual Home wrapper/native owner, memory AV ports and public DTO only; no native playback or network.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/NativeVideoPlaybackPolicy.swift' \
  'Skydown App/Utilities/Audio/SkydownMediaPlaybackCoordinator.swift' \
  'Skydown App/Services/Music/NativeAudioInterruptionObservation.swift' \
  'Skydown App/Services/Music/VideoPlaybackActivityMonitor.swift' \
  'Skydown App/Services/Music/VideoPlaybackManager.swift' \
  'Skydown App/Services/Music/HomeInlineVideoPlaybackManager.swift' \
  scripts/tests/fixtures/NativeVideoMemoryTransport.swift scripts/tests/home-native-focus.swift \
  -o "$test_output/home-native-focus-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/home-native-focus-checks" | tee "$test_output/results.log"
