#!/bin/bash
# SDK-free notice presentation only. No requests, provider calls, accounts or live data.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/Design/AIRequestNoticePresentation.swift' \
  scripts/tests/ai-request-notice-presentation.swift -o "$test_output/ai-request-notice-checks"
"$test_output/ai-request-notice-checks"
