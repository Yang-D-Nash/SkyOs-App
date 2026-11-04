#!/bin/bash
# Actual SDK-free activity policies and in-app coordinator, no browser/player/network instance.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/YouTubePlaybackCheckpoint.swift' \
  'Skydown App/Models/Music/YouTubePlaybackActivity.swift' \
  'Skydown App/Utilities/Audio/SkydownMediaPlaybackCoordinator.swift' \
  scripts/tests/youtube-playback-activity.swift \
  -o "$test_output/youtube-activity-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/youtube-activity-checks" scripts/tests/fixtures/youtube-playback-activity.json | tee "$test_output/results.log"
