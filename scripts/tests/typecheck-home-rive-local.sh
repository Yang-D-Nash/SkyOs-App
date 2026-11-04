#!/bin/bash
# Actual production policy/store/view against the real pinned Apple binary SDK. No install or app launch.
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "$0")/../.." && pwd)"
check_output="${1:?Provide an absolute SSD output directory}"
rive_framework_root="${2:?Provide the resolved RiveRuntime.xcframework directory}"
case "$check_output" in /Volumes/SkyOS-Workspace/IDE/*) ;; *) exit 2 ;; esac
case "$rive_framework_root" in /Volumes/SkyOS-Workspace/BuildCache/*/RiveRuntime.xcframework) ;; *) exit 2 ;; esac
cd "$repo_root"
mkdir -p "$check_output/module-cache"
sources=('Skydown App/Utilities/Design/SkydownHomeRivePolicy.swift'
  'Skydown App/Services/Motion/HomeRiveLightWorldStore.swift'
  'Skydown App/Views/Home/HomeRiveLightWorld.swift'
  scripts/tests/fixtures/HomePressedEnvironmentOnly.swift)
for rive_sdk in iphonesimulator iphoneos; do
  if [[ "$rive_sdk" == iphonesimulator ]]; then
    rive_target=arm64-apple-ios18.5-simulator
    rive_slice=ios-arm64_x86_64-simulator
  else
    rive_target=arm64-apple-ios18.5
    rive_slice=ios-arm64
  fi
  rive_sdk_path="$(xcrun --sdk "$rive_sdk" --show-sdk-path)"
  for rive_configuration in debug release; do
    rive_define=RIVE_PILOT_RELEASE_CHECK
    if [[ "$rive_configuration" == debug ]]; then rive_define=DEBUG; fi
    xcrun swiftc -typecheck -parse-as-library -swift-version 5 -D "$rive_define" \
      -target "$rive_target" -sdk "$rive_sdk_path" -module-cache-path "$check_output/module-cache" \
      -F "$rive_framework_root/$rive_slice" "${sources[@]}" \
      > "$check_output/$rive_sdk-$rive_configuration.log" 2>&1
  done
done
echo 'Rive Home: real SDK typecheck passed for simulator/device and debug/release. Not linking, bundle, native rendering or whole-app build acceptance.'
