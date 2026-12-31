#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:?new result directory}
tmp=$(mktemp -d /tmp/godai-rc-tests.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
bash research/validate_knowledge.sh "$dest"
clang++ -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -std=c++17 -Iinclude -Ivendor/rules -Ivendor \
    -Imobile/include src/{session,tools,resolve}.cpp mobile/*.cpp checks/rc_contract.cpp -o "$tmp/contract"
"$tmp/contract" > "$dest/contract.csv"
swift test --scratch-path "$tmp/spm" --disable-automatic-resolution > "$tmp/swift.log" 2>&1 || { tail -30 "$tmp/swift.log"; exit 1; }
grep -E 'passed \(|Executed 9' "$tmp/swift.log" | head -10 > "$dest/xctest.txt"
if [[ $# == 3 ]]; then
    clang++ -O2 -std=c++17 -Iinclude -Ivendor/rules -Ivendor src/*.cpp research/isolation.cpp "$2" -o "$tmp/isolation"
    "$tmp/isolation" "$3" > "$dest/isolation.csv"
fi
