#!/bin/bash
# Unmodified native delegate/coordinator, compiled against explicitly memory-only WK/IO ports.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Music/YouTubePlaybackCheckpoint.swift' \
  'Skydown App/Models/Music/YouTubePlaybackActivity.swift' \
  'Skydown App/Models/Music/YouTubeExternalNavigationPolicy.swift' \
  'Skydown App/Services/Music/YouTubePlaybackSession.swift' \
  'Skydown App/Services/Music/YouTubeResumeCommands.swift' \
  'Skydown App/Services/Music/YouTubeResumeMessage.swift' \
  'Skydown App/Services/Music/YouTubeResumePauseDeadline.swift' \
  'Skydown App/Services/Music/YouTubeResumeNavigationDelegate.swift' \
  'Skydown App/Services/Music/YouTubeResumeCoordinator.swift' \
  'Skydown App/Utilities/Audio/SkydownMediaPlaybackCoordinator.swift' \
  scripts/tests/fixtures/YouTubeNativeMemoryWebView.swift \
  scripts/tests/youtube-native-navigation-memory.swift \
  -o "$test_output/youtube-native-navigation-checks" 2>&1 | tee "$test_output/compile.log"
"$test_output/youtube-native-navigation-checks" | tee "$test_output/results.log"
