#!/bin/bash
# The real store + memory Auth/repository modules only, no Firebase SDK or network.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/fixtures" "$test_output/module-cache"
xcrun swiftc -emit-module -emit-library -module-cache-path "$test_output/module-cache" \
  -module-name FirebaseAuth scripts/tests/fixtures/FulfillmentMemoryAuth.swift \
  -emit-module-path "$test_output/fixtures/FirebaseAuth.swiftmodule" -o "$test_output/fixtures/libFirebaseAuth.dylib"
xcrun swiftc -parse-as-library -module-cache-path "$test_output/module-cache" \
  -I "$test_output/fixtures" -L "$test_output/fixtures" -lFirebaseAuth -Xlinker -rpath -Xlinker "$test_output/fixtures" \
  'Skydown App/Models/Order/ManualMerchFulfillment.swift' \
  'Skydown App/Models/Order/ManualFulfillmentCostInput.swift' \
  'Skydown App/Models/User/OwnerSessionContext.swift' \
  'Skydown App/Views/Shop/MerchAdminFormatting.swift' \
  'Skydown App/Views/Shop/ManualMerchFulfillmentStore.swift' \
  scripts/tests/fixtures/FulfillmentNoNetwork.swift scripts/tests/manual-fulfillment-store-recovery.swift \
  -o "$test_output/fulfillment-store-checks"
"$test_output/fulfillment-store-checks"
