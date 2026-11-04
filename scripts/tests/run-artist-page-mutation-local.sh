#!/bin/bash
# Actual transaction driver and local lease with a recording in-memory port, no Firebase.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/ArtistPageMutationVersion.swift' \
  'Skydown App/Models/Music/ArtistPageDocumentValue.swift' \
  'Skydown App/Services/Music/ArtistPageMutationLease.swift' \
  scripts/tests/artist-page-mutation.swift -o "$test_output/artist-mutation-checks"
"$test_output/artist-mutation-checks"
