#!/bin/bash
# Real production workspace/store with memory-only transport. No Firebase or live account changes.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Chat/DirectChat.swift' \
  'Skydown App/Models/Chat/DirectChatRecipient.swift' \
  'Skydown App/ViewModels/Chat/DirectChatLiveConnection.swift' \
  'Skydown App/ViewModels/Chat/DirectChatStore.swift' \
  'Skydown App/ViewModels/Chat/DirectChatWorkspace.swift' \
  scripts/tests/direct-chat-workspace.swift -o "$test_output/direct-chat-workspace-checks"
"$test_output/direct-chat-workspace-checks"
