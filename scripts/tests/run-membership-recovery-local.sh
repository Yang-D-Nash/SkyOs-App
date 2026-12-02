#!/bin/bash
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an SSD evidence directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/swift-cache"
xcrun swiftc -module-cache-path "$test_output/swift-cache" -parse-as-library \
  'Skydown App/Models/Settings/MembershipFlowPolicy.swift' \
  'Skydown App/Models/Settings/MembershipRecovery.swift' \
  'Skydown App/ViewModels/Settings/MembershipRecoveryStore.swift' \
  scripts/tests/membership-recovery.swift -o "$test_output/recovery-checks"
"$test_output/recovery-checks"
