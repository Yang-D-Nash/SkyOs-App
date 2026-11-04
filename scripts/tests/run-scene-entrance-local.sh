#!/bin/bash
# Production SDK-free entrance sequence with simulated local events only.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/Design/SkydownSceneEntranceSequence.swift' \
  scripts/tests/scene-entrance-sequence.swift -o "$test_output/scene-entrance-checks"
"$test_output/scene-entrance-checks"
