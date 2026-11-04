#!/bin/bash
# SDK-free presentation only; all compiler output stays on the workspace SSD.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/Design/DirectChatInboxPresentation.swift' \
  'Skydown App/Models/Chat/DirectChatRecipient.swift' \
  scripts/tests/direct-chat-inbox-presentation.swift -o "$test_output/direct-chat-inbox-checks"
"$test_output/direct-chat-inbox-checks"
