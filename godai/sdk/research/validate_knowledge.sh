#!/bin/bash
# No network, engine, user data or model files needed.
set -euo pipefail
cd "$(dirname "$0")/.."
out=${1:?new result directory}
shasum -a 256 -c checks/knowledge.sha256
mkdir "$out"
tmp=$(mktemp -d /tmp/godai-knowledge.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
flags=(-O2 -Wall -Wextra -Werror -std=c++17 -Iinclude -Ivendor/rules -Ivendor)
clang++ "${flags[@]}" -fsyntax-only checks/privacy_contract.cpp
for program in facts grounding transfer resolve_cases; do
    clang++ "${flags[@]}" -DSTRICT_FACTS src/{session,tools,resolve}.cpp "research/$program.cpp" -o "$tmp/$program"
    "$tmp/$program" > "$out/$program.csv"
done
awk -F, 'NR > 1 && $7 != 1 { bad=1 } END { exit bad || NR != 19 }' "$out/facts.csv"
