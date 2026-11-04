#!/bin/bash
# Actual native decisions and song/clip matching; DTO-only seam, no AVPlayer/provider IO.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/ArtistPage.swift' \
  'Skydown App/Models/Music/ArtistPageMutationVersion.swift' \
  'Skydown App/Models/Music/ArtistCatalogIdentity.swift' \
  'Skydown App/Models/Music/VideoCatalogSearchText.swift' \
  'Skydown App/Models/Music/VideoCatalogArtistIndex.swift' \
  'Skydown App/Models/VideoCatalog.swift' \
  'Skydown App/Models/Music/ArtistVideoCatalog.swift' \
  'Skydown App/Models/Music/Tracks.swift' \
  'Skydown App/Models/Music/NativeVideoPlaybackPolicy.swift' \
  'Skydown App/Models/Music/SongVideoHandoff.swift' \
  scripts/tests/native-video-playback-policy.swift \
  -o "$test_output/native-video-policy-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/native-video-policy-checks" | tee "$test_output/results.log"
