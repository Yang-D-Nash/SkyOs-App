#!/bin/bash
# Memory-only native store tests. Firestore module is a compile shim, not an SDK test.
# Usage: bash scripts/tests/run-owner-profile-checkout-local.sh /absolute/ssd/output
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/fixtures"
xcrun swiftc -emit-module -emit-library -module-name FirebaseFirestore \
  scripts/tests/fixtures/FirestoreDocumentID.swift \
  -emit-module-path "$test_output/fixtures/FirebaseFirestore.swiftmodule" \
  -o "$test_output/fixtures/libFirebaseFirestore.dylib"
fixture_flags=(-I "$test_output/fixtures" -L "$test_output/fixtures" -lFirebaseFirestore \
  -Xlinker -rpath -Xlinker "$test_output/fixtures")
xcrun swiftc "${fixture_flags[@]}" \
  'Skydown App/Utilities/PlatformContactEmails.swift' \
  'Skydown App/Models/User/User.swift' 'Skydown App/Models/User/ProfileGalleryItem.swift' \
  'Skydown App/Models/User/UserProfileServing.swift' \
  'Skydown App/ViewModels/LogIn/UserProfileViewModel.swift' \
  scripts/tests/fixtures/ProfileNoNetwork.swift scripts/tests/profile-viewmodel-session.swift \
  -o "$test_output/profile-checks"
"$test_output/profile-checks"
xcrun swiftc "${fixture_flags[@]}" \
  'Skydown App/Models/Merchandise/MerchandiseItem.swift' \
  'Skydown App/Models/Merchandise/MerchSizeGuide.swift' \
  'Skydown App/Models/Merchandise/MerchPricingPlan.swift' \
  'Skydown App/Models/CartItem/CartItem.swift' \
  'Skydown App/Models/CartItem/CartCheckoutRecovery.swift' \
  'Skydown App/Models/CartItem/CheckoutResumeRecord.swift' \
  'Skydown App/Models/CartItem/CheckoutResumeCodec.swift' \
  'Skydown App/Models/CartItem/HostedCheckoutReturnContext.swift' \
  'Skydown App/Services/Payments/CheckoutResumePersistence.swift' \
  'Skydown App/ViewModels/Cart/CheckoutResumeRecordStore.swift' \
  'Skydown App/ViewModels/Cart/CheckoutResumeStore.swift' \
  scripts/tests/fixtures/CheckoutNoNetwork.swift scripts/tests/checkout-resume-store.swift \
  -o "$test_output/checkout-checks"
"$test_output/checkout-checks"
xcrun swiftc 'Skydown App/Models/Chat/DirectChat.swift' \
  'Skydown App/Models/Chat/ChatModeration.swift' 'Skydown App/Models/Chat/ChatOperations.swift' \
  'Skydown App/ViewModels/Chat/ChatModerationStore.swift' \
  'Skydown App/ViewModels/Chat/ChatOperationsStore.swift' \
  scripts/tests/owner-editor-session.swift -o "$test_output/owner-checks"
"$test_output/owner-checks"
