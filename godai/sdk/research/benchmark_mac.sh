#!/bin/bash
# Manual local run. Inputs: existing archive, existing model directory, new output directory.
set -euo pipefail
cd "$(dirname "$0")/.."
lib=${1:?absolute path to local macOS ARM64 archive}
models=${2:?absolute path to local weights directory}
out=${3:?new output directory}
[[ "$lib" = /* && "$models" = /* && -f "$lib" && -d "$models" ]] || exit 2
mkdir "$out"
tmp=$(mktemp -d /tmp/godai-paired.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
flags=(-O2 -std=c++17 -Iinclude -Ivendor/rules -Ivendor)
clang++ "${flags[@]}" -DGODAI_EXTENDED src/*.cpp research/paired.cpp "$lib" -o "$tmp/paired"
for model in chi ka ku; do
    "$tmp/paired" "$model" "$models" > "$out/100-RC1-$model.csv"
    cp "research/results-080/070-$model.csv" "research/results-080/080-$model.csv" "$out/"
done
python3 research/paired_summary.py "$out" > "$out/summary.csv"
clang++ "${flags[@]}" src/{session,tools,resolve}.cpp research/transfer.cpp -o "$tmp/transfer"
"$tmp/transfer" > "$out/transfer.csv"
