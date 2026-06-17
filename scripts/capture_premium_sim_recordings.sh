#!/usr/bin/env bash
# Record premium 22kydwn trailer clips from the booted iOS Simulator.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${SKYDOWN_RECORDING_DIR:-$HOME/Desktop/22kydwn_recordings}"
XSIM="/Applications/Xcode.app/Contents/Developer/usr/bin/simctl"
XCODEBUILD="/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild"

mkdir -p "$OUT"

UDID="$("$XSIM" list devices booted | sed -n 's/.*(\([0-9A-F-]\{36\}\)) (Booted).*/\1/p' | head -1)"
if [[ -z "$UDID" ]]; then
  echo "Kein booted Simulator. Bitte in Xcode einen Simulator starten."
  exit 1
fi

echo "Booted simulator: $UDID"
echo "Output: $OUT"

RECORD="$OUT/22kydwn_premium_trailer_raw.mov"
FINAL="$OUT/22kydwn_premium_trailer_raw.mp4"

# Start screen recording (runs until SIGINT).
"$XSIM" io "$UDID" recordVideo --codec=h264 --force "$RECORD" &
REC_PID=$!
sleep 2

echo "Running UITest navigation (Home → AI → Music → Video → Merch)..."
"$XCODEBUILD" test \
  -project "$ROOT/Skydown App.xcodeproj" \
  -scheme "Skydown App" \
  -destination "platform=iOS Simulator,id=$UDID" \
  -only-testing:"Skydown AppUITests/Skydown_AppUITests/testPremiumTrailerCapture" \
  -skip-testing:"Skydown AppTests" \
  -resultBundlePath "$HOME/Library/Logs/22kydwn_UITestResult.xcresult" \
  CODE_SIGNING_ALLOWED=NO 2>&1 | tee "$OUT/xcodebuild.log" || true

sleep 1
kill -INT "$REC_PID" 2>/dev/null || true
wait "$REC_PID" 2>/dev/null || true

if [[ -f "$RECORD" ]]; then
  ffmpeg -y -i "$RECORD" \
    -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=24" \
    -c:v libx264 -profile:v high -pix_fmt yuv420p -movflags +faststart \
    -an "$FINAL" 2>/dev/null
  cp -f "$FINAL" "$HOME/Desktop/22kydwn_premium_trailer_raw.mp4" 2>/dev/null || true
  echo "Done: $FINAL"
  ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$FINAL" 2>/dev/null
else
  echo "Recording file missing. Check $OUT/xcodebuild.log"
  exit 1
fi
