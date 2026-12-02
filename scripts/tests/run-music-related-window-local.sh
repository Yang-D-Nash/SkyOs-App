#!/bin/bash
# Actual production window and shared synthetic vectors; no UI/player/account/network.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/MusicRelatedVideoWindow.swift' scripts/tests/music-related-window.swift \
  -o "$test_output/music-related-window-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/music-related-window-checks" scripts/tests/fixtures/music-related-window.json | tee "$test_output/results.log"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/ArtistVideoSelection.swift' 'Skydown App/Models/Music/MusicRelatedVideoWindow.swift' \
  'Skydown App/Models/Music/ArtistVideoCatalogPresentation.swift' 'Skydown App/Views/Music/ArtistRelatedVideoBindings.swift' \
  scripts/tests/music-related-bindings.swift -o "$test_output/music-related-binding-checks" 2>&1 | tee "$test_output/binding-compile.log"
"$test_output/music-related-binding-checks" | tee "$test_output/binding-results.log"
