#!/bin/bash
# Actual SDK-free policies/stores with memory transports. No Firebase, accounts or messages.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
flags=(-module-cache-path "$test_output/module-cache")
xcrun swiftc "${flags[@]}" 'Skydown App/Models/Chat/ChatWorkspaceInteraction.swift' scripts/tests/chat-workspace-interaction.swift -o "$test_output/workspace-checks"
"$test_output/workspace-checks"
xcrun swiftc "${flags[@]}" 'Skydown App/Models/Chat/DirectChat.swift' 'Skydown App/Models/Chat/ChatModeration.swift' \
  'Skydown App/ViewModels/Chat/ChatModerationStore.swift' scripts/tests/moderation-write-recovery.swift -o "$test_output/moderation-checks"
"$test_output/moderation-checks"
for suite in support-write-recovery support-session-reset; do
  xcrun swiftc "${flags[@]}" 'Skydown App/Models/Chat/DirectChat.swift' 'Skydown App/Models/Chat/SupportRequest.swift' \
    'Skydown App/ViewModels/Chat/SupportRequestStore.swift' 'Skydown App/ViewModels/Chat/SupportConversationStore.swift' \
    "scripts/tests/$suite.swift" -o "$test_output/$suite"
  "$test_output/$suite"
done
