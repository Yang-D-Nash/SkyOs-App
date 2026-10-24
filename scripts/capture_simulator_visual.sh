#!/bin/zsh
# Capture only an already running simulator. No build, launch, install or device reset.
set -eu
if [[ $# -ne 2 ]]; then
  print -u2 'Usage: zsh scripts/capture_simulator_visual.sh SIMULATOR_UUID OUTPUT.png'
  exit 1
fi
simulator_id="$1"
capture_path="$2"
if [[ ! "$simulator_id" =~ '^[A-Fa-f0-9-]{36}$' || "$capture_path" != /*.png || -e "$capture_path" ]]; then
  print -u2 'Expected simulator UUID and a new absolute PNG path.'
  exit 1
fi
xcrun simctl io "$simulator_id" screenshot "$capture_path"
print 'Screenshot captured. Visual inspection is still required; this is not functional acceptance.'
