#!/bin/bash
# Production stores with memory-only transports. No Firebase SDK, network or real account changes.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/task-fixtures" "$test_output/module-cache"
swift_flags=(-module-cache-path "$test_output/module-cache")
support_sources=('Skydown App/Models/Chat/DirectChat.swift' 'Skydown App/Models/Chat/SupportRequest.swift'
  'Skydown App/ViewModels/Chat/SupportRequestStore.swift' 'Skydown App/ViewModels/Chat/SupportConversationStore.swift')
for suite in support-write-recovery support-session-reset; do
  xcrun swiftc "${swift_flags[@]}" "${support_sources[@]}" "scripts/tests/$suite.swift" -o "$test_output/$suite"
  "$test_output/$suite" | tee "$test_output/$suite.log"
done
xcrun swiftc "${swift_flags[@]}" 'Skydown App/Models/Chat/DirectChat.swift' \
  'Skydown App/Models/Chat/DirectChatRecipient.swift' 'Skydown App/Models/Chat/DirectChatAccountEpoch.swift' \
  'Skydown App/ViewModels/Chat/DirectChatLiveConnection.swift' 'Skydown App/ViewModels/Chat/DirectChatStore.swift' \
  scripts/tests/chat-reconnect-state.swift -o "$test_output/chat-reconnect-state"
"$test_output/chat-reconnect-state" | tee "$test_output/chat-reconnect-state.log"
for sdk in Firestore Auth; do
  xcrun swiftc "${swift_flags[@]}" -emit-module -emit-library -module-name "Firebase$sdk" \
    "scripts/tests/fixtures/TaskMemory$sdk.swift" \
    -emit-module-path "$test_output/task-fixtures/Firebase$sdk.swiftmodule" \
    -o "$test_output/task-fixtures/libFirebase$sdk.dylib"
done
xcrun swiftc "${swift_flags[@]}" -I "$test_output/task-fixtures" -L "$test_output/task-fixtures" \
  -lFirebaseFirestore -lFirebaseAuth -Xlinker -rpath -Xlinker "$test_output/task-fixtures" \
  'Skydown App/Models/Task/TaskItem.swift' 'Skydown App/Services/Tasks/TaskStore.swift' \
  scripts/tests/task-account-isolation.swift -o "$test_output/task-account-isolation"
"$test_output/task-account-isolation" | tee "$test_output/task-account-isolation.log"
