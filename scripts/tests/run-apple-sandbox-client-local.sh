#!/bin/bash
set -euo pipefail
repo_dir="$(cd "$(dirname "$0")/../.." && pwd)"
artifact_dir="$(mktemp -d /Volumes/SkyOS-Workspace/IDE/AppleSandboxClient-LocalTests.XXXXXX)"
printf 'Local test artifacts: %s\n' "$artifact_dir"
sdk_dir="$(xcrun --sdk macosx --show-sdk-path)"
src_dir="$repo_dir/tools/AppleSandboxClient/Sources"
test_dir="$repo_dir/scripts/tests/apple-sandbox-client"
# Explicit source allowlist: no real gateway, device Keychain/protection, composition or UI is linked.
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -D DEBUG -parse-as-library -sdk "$sdk_dir" \
  -module-name SandboxLocalTests -module-cache-path "$artifact_dir/ModuleCache" \
  "$src_dir/SandboxPolicy.swift" "$src_dir/SandboxCaptureContracts.swift" \
  "$src_dir/SandboxCaptureStore.swift" "$src_dir/AttemptJournal.swift" \
  "$src_dir/ProtectedReceiptStore.swift" "$src_dir/LocalReceiptFiles.swift" \
  "$test_dir/TestSupport.swift" "$test_dir/StorageFakes.swift" \
  "$test_dir/PolicyCases.swift" "$test_dir/WorkflowCases.swift" \
  "$test_dir/PersistenceCases.swift" "$test_dir/Runner.swift" \
  -o "$artifact_dir/SandboxLocalTests"
test_linkage="$(otool -L "$artifact_dir/SandboxLocalTests")"
case "$test_linkage" in
  *StoreKit.framework*|*Security.framework*|*Firebase*|*Genkit*)
    printf 'Rejected: a device or cloud SDK entered the local test executable.\n' >&2
    exit 1 ;;
esac
printf 'Local test linkage checked: no StoreKit, Security, Firebase or Genkit framework.\n'
"$artifact_dir/SandboxLocalTests" "$artifact_dir/Fixtures"
