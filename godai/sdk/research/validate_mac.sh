#!/bin/bash
# Manual, offline SDK-only validation. No installations, external services or app targets.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${1:?local combined macOS ARM64 archive required}"
: "${2:?local directory with three GGUF files required}"
: "${3:?new results directory required}"
lib=$1
models=$2
out=$3
[[ "$lib" = /* && "$models" = /* && -f "$lib" && -d "$models" ]] || exit 2
mkdir "$out"
tmp=$(mktemp -d /tmp/godai-validate.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
flags=(-O2 -std=c++17 -Iinclude -Ivendor/rules -Ivendor -Imobile/include)
clang++ "${flags[@]}" -fsyntax-only checks/privacy_contract.cpp
clang++ "${flags[@]}" src/{session,tools,resolve}.cpp research/resolve_cases.cpp -o "$tmp/rules"
"$tmp/rules" > "$out/rules.csv"
clang++ "${flags[@]}" src/*.cpp research/engine_mac.cpp "$lib" -o "$tmp/engine"
clang++ "${flags[@]}" src/*.cpp research/isolation.cpp "$lib" -o "$tmp/isolation"
"$tmp/isolation" "$models" > "$out/isolation.csv"
for profile in chi ka ku; do
    "$tmp/engine" "$profile" "$models" > "$out/$profile.csv"
done
python3 research/summary.py "$out" > "$out/summary.csv"
swift test --scratch-path "$tmp/spm" --disable-automatic-resolution
for source in src/{session,tools,resolve}.cpp mobile/*.cpp; do
    clang++ "${flags[@]}" -c "$source" -o "$tmp/$(basename "$source").o"
done
swiftc -O -I mobile/include -emit-module -module-name GodaiSDK -emit-library -static apple/*.swift \
    -emit-module-path "$tmp/GodaiSDK.swiftmodule" -o "$tmp/libGodaiSDK.a"
swiftc -O -parse-as-library -I mobile/include -I "$tmp" research/SwiftModels.swift "$tmp/libGodaiSDK.a" \
    "$tmp"/*.cpp.o -lc++ -Xlinker -force_load -Xlinker "$lib" -o "$tmp/swift-models"
"$tmp/swift-models" "$models" > "$out/swift.txt"
