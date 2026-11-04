#!/bin/bash
# SDK-free loaded-session presentation only; no requests, account access or live data.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/AI/AIConversationSessionWindow.swift' \
  scripts/tests/ai-conversation-session-window.swift -o "$test_output/ai-conversation-session-window-checks"
"$test_output/ai-conversation-session-window-checks"
