#!/bin/bash
# Actual pure status priority only; no provider, account, browser, network or timer wait.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/YouTubePlayerLoadPresentation.swift' scripts/tests/youtube-player-load-presentation.swift \
  -o "$test_output/youtube-player-load-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/youtube-player-load-checks" | tee "$test_output/results.log"
