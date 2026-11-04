#!/bin/bash
# Approved memory-only cart checks. SDK shim is compile-only; no real cart/account/storage IO.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/fixtures" "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" -emit-module -emit-library -module-name FirebaseFirestore \
  scripts/tests/fixtures/FirestoreDocumentID.swift \
  -emit-module-path "$test_output/fixtures/FirebaseFirestore.swiftmodule" \
  -o "$test_output/fixtures/libFirebaseFirestore.dylib"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  -I "$test_output/fixtures" -L "$test_output/fixtures" -lFirebaseFirestore \
  -Xlinker -rpath -Xlinker "$test_output/fixtures" \
  'Skydown App/Models/Merchandise/MerchandiseItem.swift' \
  'Skydown App/Models/Merchandise/MerchSizeGuide.swift' \
  'Skydown App/Models/Merchandise/MerchPricingPlan.swift' \
  'Skydown App/Models/CartItem/CartItem.swift' \
  'Skydown App/Models/CartItem/MerchCartAddition.swift' \
  'Skydown App/Services/Merchandise/MerchandiseVariantResolver.swift' \
  'Skydown App/Models/CartItem/CartCheckoutRecovery.swift' \
  'Skydown App/Models/CartItem/CheckoutResumeRecord.swift' \
  'Skydown App/Models/CartItem/CheckoutResumeCodec.swift' \
  'Skydown App/Models/CartItem/HostedCheckoutReturnContext.swift' \
  'Skydown App/Services/Payments/CheckoutResumePersistence.swift' \
  'Skydown App/ViewModels/Cart/CheckoutResumeRecordStore.swift' \
  'Skydown App/ViewModels/Cart/CheckoutResumeStore.swift' \
  scripts/tests/fixtures/CheckoutNoNetwork.swift scripts/tests/merch-cart-add.swift \
  -o "$test_output/merch-cart-add-checks"
"$test_output/merch-cart-add-checks"
