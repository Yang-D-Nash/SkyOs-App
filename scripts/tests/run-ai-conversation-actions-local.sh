#!/bin/bash
# Pure local context/draft checks only. No app, storage, model, Firebase or live changes.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/AI/AIConversationActionContext.swift' \
  scripts/tests/ai-conversation-actions.swift -o "$test_output/ai-conversation-action-checks"
"$test_output/ai-conversation-action-checks"
