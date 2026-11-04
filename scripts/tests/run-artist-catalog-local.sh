#!/bin/bash
# Actual catalog owner/algorithms + memory DTO/transport fixture; never links Firebase.
# Usage: bash scripts/tests/run-artist-catalog-local.sh /absolute/ssd/output
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/VideoCatalog.swift' \
  'Skydown App/Models/Music/ArtistPageMutationVersion.swift' \
  'Skydown App/Models/Music/ArtistPage.swift' \
  'Skydown App/Models/Music/ArtistCatalogIdentity.swift' \
  'Skydown App/Models/Music/VideoCatalogSearchText.swift' \
  'Skydown App/Models/Music/VideoCatalogArtistIndex.swift' \
  'Skydown App/Models/Music/ArtistVideoCatalog.swift' \
  'Skydown App/Models/Music/ArtistVideoCatalogSnapshot.swift' \
  'Skydown App/ViewModels/Music/ArtistVideoCatalogViewModel.swift' \
  'Skydown App/Utilities/SkydownQueuedPresentation.swift' \
  scripts/tests/fixtures/ArtistCatalogNoNetwork.swift scripts/tests/artist-catalog-state.swift \
  -o "$test_output/artist-catalog-checks"
"$test_output/artist-catalog-checks"
