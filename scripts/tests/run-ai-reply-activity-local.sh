#!/bin/bash
# SDK-free presentation checks only, with all output on the configured SSD.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/Design/AIReplyActivityPresentation.swift' \
  scripts/tests/ai-reply-activity-presentation.swift -o "$test_output/ai-reply-activity-checks"
"$test_output/ai-reply-activity-checks"
