#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:?new absolute directory}
[[ "$dest" = /* && ! -e "$dest" ]] || exit 2
mkdir "$dest"
for sdk in iphoneos iphonesimulator; do
    target=arm64-apple-ios15.0
    if [[ $sdk == iphonesimulator ]]; then target=$target-simulator; fi
    dir="$dest/$sdk"
    mkdir "$dir"
    path=$(xcrun --sdk "$sdk" --show-sdk-path)
    export SDKROOT="$path"
    for src in src/{session,tools,resolve}.cpp mobile/*.cpp; do
        clang++ -isysroot "$path" -target "$target" -std=c++17 -O2 -Wall -Wextra -Werror \
            -Iinclude -Ivendor/rules -Ivendor -Imobile/include -c "$src" -o "$dir/$(basename "$src").o"
    done
    flags=(-target "$target" -sdk "$path" -O -I mobile/include)
    swiftc "${flags[@]}" -emit-module -module-name GodaiSDK -emit-library -static apple/*.swift \
        -emit-module-path "$dir/GodaiSDK.swiftmodule" -o "$dir/libGodaiSDK.a"
    swiftc "${flags[@]}" -parse-as-library -I "$dir" release/Smoke.swift "$dir/libGodaiSDK.a" \
        "$dir"/*.cpp.o -lc++ -o "$dir/smoke"
done
