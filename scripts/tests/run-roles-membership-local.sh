#!/bin/bash
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide absolute SSD output directory}"
case "$test_output" in /*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/fixtures"
# Compile-only DocumentID/Timestamp shim, no SDK IO or decoding proof.
xcrun swiftc -emit-module -emit-library -module-name FirebaseFirestore \
  scripts/tests/fixtures/FirestoreDocumentID.swift \
  -emit-module-path "$test_output/fixtures/FirebaseFirestore.swiftmodule" \
  -o "$test_output/fixtures/libFirebaseFirestore.dylib"
xcrun swiftc -I "$test_output/fixtures" -L "$test_output/fixtures" -lFirebaseFirestore \
  -Xlinker -rpath -Xlinker "$test_output/fixtures" \
  'Skydown App/Utilities/PlatformContactEmails.swift' 'Skydown App/Models/User/User.swift' \
  'Skydown App/Models/User/OwnerSessionContext.swift' 'Skydown App/Models/MembershipOpsServing.swift' \
  'Skydown App/ViewModels/Settings/ManagedUsersStateStore.swift' \
  'Skydown App/Services/Payments/MembershipOpsCommandCenterStore.swift' \
  scripts/tests/fixtures/OwnerEditorsNoNetwork.swift scripts/tests/roles-membership-session.swift \
  -o "$test_output/roles-membership-checks"
"$test_output/roles-membership-checks"
