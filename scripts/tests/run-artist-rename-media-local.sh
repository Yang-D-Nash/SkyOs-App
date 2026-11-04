#!/bin/bash
# Production read-side resolver/catalog/owners, recording memory services only.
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
  'Skydown App/Models/Music/VideoCatalogSearchText.swift' \
  'Skydown App/Models/Music/VideoCatalogArtistIndex.swift' \
  'Skydown App/Models/Music/ArtistPageCatalogResolver.swift' \
  'Skydown App/Models/Music/ArtistVideoCatalog.swift' 'Skydown App/Models/VideoCatalog.swift' \
  'Skydown App/Models/Music/ArtistVideoCatalogSnapshot.swift' \
  'Skydown App/Models/Music/Tracks.swift' \
  'Skydown App/ViewModels/Music/ArtistVideoCatalogViewModel.swift' \
  'Skydown App/ViewModels/Music/ArtistPageTracksViewModel.swift' \
  'Skydown App/ViewModels/Music/MusicCatalogViewModel.swift' \
  scripts/tests/fixtures/ArtistCatalogNoNetwork.swift scripts/tests/artist-rename-media.swift \
  -o "$test_output/artist-rename-media-checks"
"$test_output/artist-rename-media-checks"
