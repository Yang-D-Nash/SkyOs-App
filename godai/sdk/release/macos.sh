#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
dest=${1:?new absolute directory}
[[ "$dest" = /* && ! -e "$dest" ]] || exit 2
export ZERO_AR_DATE=1
cmake -S . -B "$dest" -G Ninja -DCMAKE_BUILD_TYPE=Release -DGODAI_SDK_RESEARCH=ON
cmake --build "$dest" --target godai_resolve_cases -j2
"$dest/godai_resolve_cases"
