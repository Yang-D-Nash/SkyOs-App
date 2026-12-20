# Godai timing recorder probe

Run from the repository root. The Swift command compiles the iOS recorder for
the local macOS host. The Kotlin command compiles the Android debug recorder
for the local JVM with small substitutes for the Android clock, Logcat and
delivery enum. Neither command starts an app or runs an app test suite.

```sh
out=$(mktemp -d '/Volumes/SkyOS-Workspace/BuildCache/GodaiTimingProbe.XXXXXX')
swiftc -D DEBUG 'Skydown App/Utilities/AI/BotInteractionPhase.swift' \
  'Skydown App/ViewModels/AI/GodaiTextDebugTiming.swift' \
  scripts/godai-timing-probe/ios/GodaiTimingProbe.swift -o "$out/ios-probe"
"$out/ios-probe" > "$out/ios-timing.log"

# Supply local JDK and cached Kotlin compiler/runtime jars; no downloads.
# SKYOS_KOTLIN_COMPILER_CP: compiler, stdlib, script runtime, reflect,
# daemon embeddable, coroutines and annotations, as a colon-delimited classpath.
# SKYOS_KOTLIN_RUNTIME_CP: stdlib and annotations, as a colon-delimited classpath.
"$SKYOS_PROBE_JAVA" -cp "$SKYOS_KOTLIN_COMPILER_CP" org.jetbrains.kotlin.cli.jvm.K2JVMCompiler \
  -no-stdlib -no-reflect -jvm-target 17 -classpath "$SKYOS_KOTLIN_RUNTIME_CP" \
  -d "$out/android-classes" androidApp/src/debug/java/com/nash/skyos/ui/viewmodel/AiTextTiming.kt \
  scripts/godai-timing-probe/android/*.kt
"$SKYOS_PROBE_JAVA" -cp "$out/android-classes:$SKYOS_KOTLIN_RUNTIME_CP" \
  com.nash.skyos.ui.viewmodel.GodaiTimingProbeKt > "$out/android-timing.log"
cmp "$out/ios-timing.log" "$out/android-timing.log"
```

Expected: three identical lines, one each for streaming, a complete response
and cancellation. All elapsed times are prescribed by the fixtures. Do not mix
these logs with real cold/warm measurements.

## Separate native UI probes

`ios-native/` is a small UIKit app using the same Debug recorder; compile it
with the installed iOS Simulator SDK, the `arm64-apple-ios27.0-simulator`
target, module name `GodaiNativeProbe` and `-D DEBUG`. Place its plist and
executable in an isolated app bundle. Use a separate `simctl --set` directory
and an explicit simulator UUID. It writes one file per batch in its own
Documents container.

`android-native/` uses Android views, the same Debug recorder, the local SDK
and no app network permission. Build only the probe sources, recorder and
delivery enum; use isolated debug signing and verify the resulting package ID
and permissions. Target an explicit emulator serial in a temporary or
read-only AVD session. Filter Logcat to the dedicated probe PID and event tags.

Neither probe includes the Skydown app, app configuration, accounts,
credentials or model SDKs. The package ID is `com.skydown.godai.timingprobe`;
never install these artifacts on a real device or submit them to a store.
