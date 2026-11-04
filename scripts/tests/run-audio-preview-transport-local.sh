#!/bin/bash
# Actual native audio adapter/controller with memory-only AV and audio-session ports.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/Tracks.swift' \
  'Skydown App/Models/Music/MusicPreviewController.swift' \
  'Skydown App/Utilities/Audio/SkydownMediaPlaybackCoordinator.swift' \
  'Skydown App/Services/Music/NativeAudioInterruptionObservation.swift' \
  'Skydown App/Utilities/Audio/AudioPlayManager.swift' \
  scripts/tests/fixtures/NativeVideoMemoryTransport.swift \
  scripts/tests/audio-preview-transport-memory.swift \
  -o "$test_output/audio-preview-transport-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/audio-preview-transport-checks" | tee "$test_output/results.log"
