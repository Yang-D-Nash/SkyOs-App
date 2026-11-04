#!/bin/bash
# Actual Foundation-only policy and formatter, with a local Bundle resource-URL port.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/YouTubePlaybackCheckpoint.swift' \
  'Skydown App/Models/Music/YouTubeExternalNavigationPolicy.swift' \
  'Skydown App/Services/Music/YouTubeResumeDocument.swift' \
  scripts/tests/youtube-document-navigation.swift \
  -o "$test_output/youtube-document-navigation-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/youtube-document-navigation-checks" "$repo_root" | tee "$test_output/results.log"
