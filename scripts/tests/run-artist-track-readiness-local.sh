#!/bin/bash
# Actual track owner plus continuation-only memory service; no provider, URL or database execution.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/Tracks.swift' \
  'Skydown App/ViewModels/Music/ArtistPageTracksViewModel.swift' \
  scripts/tests/fixtures/MusicNoNetwork.swift \
  scripts/tests/artist-track-readiness.swift \
  -o "$test_output/artist-track-readiness-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/artist-track-readiness-checks" | tee "$test_output/results.log"
