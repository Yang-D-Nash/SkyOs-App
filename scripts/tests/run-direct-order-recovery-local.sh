#!/bin/bash
# Actual values and admission rules only. Compile-only Firestore wrapper, no SDK/device IO.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD evidence directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/fixtures" "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" -emit-module -emit-library -module-name FirebaseFirestore \
  scripts/tests/fixtures/FirestoreDocumentID.swift -emit-module-path "$test_output/fixtures/FirebaseFirestore.swiftmodule" \
  -o "$test_output/fixtures/libFirebaseFirestore.dylib"
xcrun swiftc -swift-version 5 -parse-as-library -module-cache-path "$test_output/module-cache" \
  -I "$test_output/fixtures" -L "$test_output/fixtures" -lFirebaseFirestore -Xlinker -rpath -Xlinker "$test_output/fixtures" \
  'Skydown App/Models/Merchandise/MerchandiseItem.swift' 'Skydown App/Models/Merchandise/MerchSizeGuide.swift' \
  'Skydown App/Models/Merchandise/MerchPricingPlan.swift' 'Skydown App/Models/CartItem/CartItem.swift' \
  'Skydown App/Models/CartItem/DirectOrderJournal.swift' 'Skydown App/Models/CartItem/DirectOrderRecoverySelection.swift' \
  'Skydown App/Models/CartItem/DirectOrderResumeAdmission.swift' scripts/tests/direct-order-recovery-selection.swift \
  -o "$test_output/recovery-selection-checks"
"$test_output/recovery-selection-checks"
