#!/bin/bash
# Actual pure global-query/index/snapshot against shared fixtures, no SDK/provider/app startup.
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
  'Skydown App/Models/Music/VideoCatalogArtistIndex.swift' \
  'Skydown App/Models/Music/VideoCatalogSearchText.swift' \
  'Skydown App/Models/Music/VideoCatalogSearchSnapshot.swift' \
  'Skydown App/Models/VideoCatalog.swift' \
  scripts/tests/fixtures/ArtistCatalogNoNetwork.swift scripts/tests/video-catalog-alias-search.swift \
  -o "$test_output/video-catalog-alias-checks"
"$test_output/video-catalog-alias-checks" scripts/tests/fixtures/video-catalog-alias-search.json
