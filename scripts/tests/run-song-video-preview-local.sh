#!/bin/bash
# Actual service/controller/gate; common Android/iOS fixture and injected memory transport only.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/Tracks.swift' \
  'Skydown App/Models/Music/MusicPreviewController.swift' \
  'Skydown App/Models/Music/ArtistMediaPreviewGate.swift' \
  'Skydown App/Services/Music/MusicPreviewSession.swift' \
  scripts/tests/song-video-preview-handoff.swift \
  -o "$test_output/song-video-preview-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/song-video-preview-checks" scripts/tests/fixtures/song-video-preview-handoff.json | tee "$test_output/results.log"
