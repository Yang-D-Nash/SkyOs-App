#!/bin/bash
# Production SDK-free artist editor state; memory data only, no Firebase.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
test_output="${1:?Provide an absolute SSD output directory}"
case "$test_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$test_output/module-cache"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Settings/ArtistPageEditorDraft.swift' \
  scripts/tests/artist-page-editor-draft.swift -o "$test_output/artist-editor-checks"
"$test_output/artist-editor-checks"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/Models/Settings/ArtistPageDeletionState.swift' \
  scripts/tests/artist-page-deletion.swift -o "$test_output/artist-deletion-checks"
"$test_output/artist-deletion-checks"
xcrun swiftc -module-cache-path "$test_output/module-cache" \
  'Skydown App/ViewModels/Settings/ArtistPageEditorCommand.swift' \
  scripts/tests/artist-page-editor-command.swift -o "$test_output/artist-command-checks"
"$test_output/artist-command-checks"
