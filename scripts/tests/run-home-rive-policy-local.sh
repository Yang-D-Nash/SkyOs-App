#!/bin/bash
# SDK-free policy only. No Rive runtime, native renderer, model calls or live data.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Utilities/Design/SkydownHomeRivePolicy.swift' \
  scripts/tests/home-rive-policy.swift -o "$test_output/home-rive-policy-checks"
"$test_output/home-rive-policy-checks"
