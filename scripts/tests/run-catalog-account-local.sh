#!/bin/bash
# Actual pure policies and existing role/membership stores with memory adapters. No live services.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache" "$test_output/fixtures"
flags=(-module-cache-path "$test_output/module-cache")
xcrun swiftc "${flags[@]}" -parse-as-library 'Skydown App/Models/Settings/ManagedAccountEditorInput.swift' \
  'Skydown App/Models/Merchandise/CatalogEditorAttempt.swift' scripts/tests/catalog-account-editors.swift -o "$test_output/editor-checks"
"$test_output/editor-checks" scripts/tests/fixtures/catalog-account-editors.json
xcrun swiftc "${flags[@]}" -emit-module -emit-library -module-name FirebaseFirestore scripts/tests/fixtures/FirestoreDocumentID.swift \
  -emit-module-path "$test_output/fixtures/FirebaseFirestore.swiftmodule" -o "$test_output/fixtures/libFirebaseFirestore.dylib"
xcrun swiftc "${flags[@]}" -I "$test_output/fixtures" -L "$test_output/fixtures" -lFirebaseFirestore \
  -Xlinker -rpath -Xlinker "$test_output/fixtures" 'Skydown App/Utilities/PlatformContactEmails.swift' \
  'Skydown App/Models/User/User.swift' 'Skydown App/Models/User/OwnerSessionContext.swift' 'Skydown App/Models/MembershipOpsServing.swift' \
  'Skydown App/ViewModels/Settings/ManagedUsersStateStore.swift' 'Skydown App/Services/Payments/MembershipOpsCommandCenterStore.swift' \
  scripts/tests/fixtures/OwnerEditorsNoNetwork.swift scripts/tests/roles-membership-session.swift -o "$test_output/roles-membership-checks"
"$test_output/roles-membership-checks"
