#!/bin/bash
# Actual local draft/submission owner with a memory-only service seam, no Firebase SDK linked.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -swift-version 5 -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/ProductionCalculator/ProductionContactReadiness.swift' \
  'Skydown App/Models/ProductionCalculator/ProductionCalculatorModels.swift' \
  'Skydown App/Models/User/OwnerSessionContext.swift' \
  'Skydown App/ViewModels/ProductionCalculator/ProductionCalculatorViewModel.swift' \
  'Skydown App/ViewModels/ProductionCalculator/ProductionLeadSubmissionStore.swift' \
  scripts/tests/production-lead-submission.swift \
  -o "$test_output/production-lead-memory"
"$test_output/production-lead-memory"
