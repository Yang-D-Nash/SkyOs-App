#!/bin/bash
# Compiles actual production state/helpers with a fail-closed memory transport fixture.
# Usage: bash scripts/tests/run-music-reference-local.sh /absolute/ssd/output
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/Tracks.swift' \
  'Skydown App/ViewModels/Music/MusicCatalogViewModel.swift' \
  'Skydown App/Utilities/SkydownQueuedPresentation.swift' \
  'Skydown App/Services/Music/MusicArtistSearch.swift' \
  scripts/tests/fixtures/MusicNoNetwork.swift scripts/tests/music-reference-state.swift \
  -o "$test_output/music-reference-checks"
"$test_output/music-reference-checks"
