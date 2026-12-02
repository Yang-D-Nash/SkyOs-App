#!/bin/bash
# Actual production presentation values and provider-source policy only; no SDK/network/player.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/Tracks.swift' \
  'Skydown App/Models/Music/ArtistVideoSelection.swift' \
  'Skydown App/Models/Music/MusicRelatedVideoWindow.swift' \
  'Skydown App/Models/Music/YouTubePlaybackCheckpoint.swift' \
  'Skydown App/Models/Music/ArtistVideoCatalogPresentation.swift' \
  'Skydown App/Models/Music/ArtistCatalogFocusSource.swift' \
  scripts/tests/artist-video-presentation.swift \
  -o "$test_output/artist-video-presentation-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/artist-video-presentation-checks" | tee "$test_output/results.log"
