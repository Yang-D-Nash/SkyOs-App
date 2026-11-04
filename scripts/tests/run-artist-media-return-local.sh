#!/bin/bash
# Actual SDK-free artist navigation/gate against shared Android/Swift scenarios.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/ArtistPage.swift' \
  'Skydown App/Models/Music/ArtistPageMutationVersion.swift' \
  'Skydown App/Models/Music/ArtistCatalogIdentity.swift' \
  'Skydown App/Models/Music/ArtistPageCatalogResolver.swift' \
  'Skydown App/Models/Music/ArtistVideoCatalog.swift' \
  'Skydown App/Models/Music/VideoCatalogArtistIndex.swift' \
  'Skydown App/Models/Music/VideoCatalogSearchText.swift' \
  'Skydown App/Models/VideoCatalog.swift' \
  'Skydown App/Models/Music/ArtistMediaHandoff.swift' \
  'Skydown App/Models/Music/ArtistMediaPresentationState.swift' \
  'Skydown App/Models/Music/ArtistMediaPreviewGate.swift' \
  scripts/tests/fixtures/ArtistCatalogNoNetwork.swift scripts/tests/artist-media-return-flow.swift \
  -o "$test_output/artist-media-return-checks"
"$test_output/artist-media-return-checks" scripts/tests/fixtures/artist-media-return-flow.json
xcrun swiftc -swift-version 5 -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/VideoHubSelectionDecision.swift' scripts/tests/video-hub-selection.swift \
  -o "$test_output/video-selection-checks"
"$test_output/video-selection-checks"
xcrun swiftc -swift-version 5 -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/Tracks.swift' 'Skydown App/Models/Music/MusicPreviewController.swift' \
  scripts/tests/music-preview-session.swift -o "$test_output/preview-controller-checks"
"$test_output/preview-controller-checks"
