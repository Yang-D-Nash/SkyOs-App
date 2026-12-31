#!/bin/bash
# Host JVM smoke using classes.jar from the AAR and the same JNI sources for macOS.
set -euo pipefail
cd "$(dirname "$0")/.."
aar=${1:?AAR file}
tmp=$(mktemp -d /tmp/godai-android-check.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
jar="$ANDROID_HOME/platforms/android-37.0/android.jar"
kotlinc=${KOTLINC:-"/Applications/Android Studio.app/Contents/plugins/Kotlin/kotlinc/bin/kotlinc"}
unzip -tq "$aar"
unzip -p "$aar" classes.jar > "$tmp/classes.jar"
unzip -p "$aar" AndroidManifest.xml > "$tmp/manifest"
if grep -q 'uses-permission' "$tmp/manifest"; then exit 2; fi
clang++ -O2 -std=c++17 -dynamiclib -I"$JAVA_HOME/include" -I"$JAVA_HOME/include/darwin" \
    -Iinclude -Ivendor/rules -Ivendor -Imobile/include src/{session,tools,resolve}.cpp \
    mobile/*.cpp android/jni.cpp -o "$tmp/libgodai_sdk_mobile.dylib"
"$kotlinc" release/Smoke.kt -classpath "$tmp/classes.jar:$jar" -include-runtime -d "$tmp/smoke.jar"
"$JAVA_HOME/bin/java" -Djava.library.path="$tmp" -cp "$tmp/smoke.jar:$tmp/classes.jar:$jar" SmokeKt
"$ANDROID_HOME/build-tools/36.0.0/d8" --min-api 26 --lib "$jar" --classpath "$(dirname "$kotlinc")/../lib/kotlin-stdlib.jar" \
    --output "$tmp" "$tmp/classes.jar"
test -s "$tmp/classes.dex"
echo "D8 API 26 OK"
mkdir "$tmp/optimized"
unzip -p "$aar" proguard.txt > "$tmp/rules.pro"
echo '-keep,allowoptimization public class de.skydown.godai.sdk.Godai { public *; }' >> "$tmp/rules.pro"
klib="$(dirname "$kotlinc")/../lib"
"$JAVA_HOME/bin/java" -Xmx1g -cp "$ANDROID_HOME/build-tools/36.0.0/lib/d8.jar" com.android.tools.r8.R8 \
    --release --min-api 26 --lib "$jar" --lib "$klib/kotlin-stdlib.jar" --lib "$klib/annotations-13.0.jar" \
    --pg-conf "$tmp/rules.pro" --output "$tmp/optimized" "$tmp/classes.jar"
python3 - "$tmp/optimized/classes.dex" <<'PY'
from pathlib import Path
import sys
dex = Path(sys.argv[1]).read_bytes()
for name in ("resolveNative", "reviewNative", "probeNative", "filenameNative", "generateNative",
             "Lde/skydown/godai/sdk/ModelTurn;", "verify", "cancelled", "accept"):
    if name.encode() + b"\0" not in dex:
        raise SystemExit("Missing JNI symbol: " + name)
print("R8 API 26 JNI names OK")
PY
