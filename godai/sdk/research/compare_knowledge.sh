#!/bin/bash
# New local results only, with the frozen 0.8.0 observations for comparison.
set -euo pipefail
cd "$(dirname "$0")/.."
lib=${1:?absolute path to the macOS ARM64 archive}
models=${2:?absolute directory of local weights}
out=${3:?new output directory}
[[ "$lib" = /* && "$models" = /* && -f "$lib" && -d "$models" ]] || exit 2
bash research/validate_knowledge.sh "$out"
tmp=$(mktemp -d /tmp/godai-reference.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
clang++ -O2 -Wall -Wextra -Werror -std=c++17 -Iinclude -Ivendor/rules -Ivendor src/*.cpp research/facts.cpp "$lib" -o "$tmp/ordinary"
for model in chi ka ku; do
    "$tmp/ordinary" "$model" "$models" > "$out/100-RC1-$model.csv"
    cp "research/results-090/080-$model.csv" "$out/"
done
python3 research/knowledge_summary.py "$out" > "$out/summary.csv"
