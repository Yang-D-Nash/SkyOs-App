#!/bin/bash
# Pure production identity and write planning. No SDK, account or provider requests.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/ArtistPageMutationVersion.swift' \
  'Skydown App/Models/Music/ArtistCatalogIdentity.swift' \
  scripts/tests/artist-catalog-identity.swift -o "$test_output/artist-catalog-identity-checks"
"$test_output/artist-catalog-identity-checks"
