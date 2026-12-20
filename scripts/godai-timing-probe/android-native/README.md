# Isolated Android Godai timing probe

This Activity belongs to `com.skydown.godai.timingprobe`, not the released app.
It publishes synthetic text by changing native Android `TextView` properties
on the main thread. The actual Godai debug recorder uses Android's monotonic clock.
There is no Internet permission, SDK initialization, account or provider call.
Times measure state publication at programmed delays, not frame presentation,
model speed, production performance or a device parity threshold.

Compile the Activity, the existing `src/debug/…/AiTextTiming.kt` recorder and
`../android/AiTextDelivery.kt` with the locally cached Kotlin/JVM compiler and
Android SDK's `android.jar`. Do not include the headless probe's clock or log stubs.
Link this manifest using `aapt2`, convert only the compiled probe and Kotlin stdlib
to DEX using `d8`, add `classes.dex`, zipalign and sign with a temporary local
test key. Keep all generated files outside the repository. Verify the signature
and check with `aapt2 dump permissions` that the package requests no permissions.

For an authorized local run only, use a known emulator serial, confirm its AVD
name and completed boot, and only install the probe package. If launching an
existing AVD, use read-only mode with snapshot loading and saving disabled and
verify that original user-data images are opened read-only. No reset or global
network changes are needed. Do not select or install on a physical device.

```sh
adb -s "$PROBE_EMULATOR" emu avd name
adb -s "$PROBE_EMULATOR" shell getprop sys.boot_completed
adb -s "$PROBE_EMULATOR" install "$PROBE_APK"
adb -s "$PROBE_EMULATOR" shell am start -W -n com.skydown.godai.timingprobe/.ProbeActivity
adb -s "$PROBE_EMULATOR" logcat -d -v raw -s GodaiNativeProbe:I GodaiTextTiming:D '*:S'
```

After the finished marker, stop **only this probe's** process and start it again
for a second process-launch observation in the same Android boot. Do not label
that second launch a warm same-process sample. An explicit `--ez run_again true`
on the existing top Activity instead repeats the matrix in the same Activity.

Each matrix records one streamed answer, one complete-response answer and one
cancelled answer; the fixture deliberately calls the recorder after cancellation
to check that no duplicate line is emitted. Keep only the two probe Logcat tags
and, if needed, screenshots showing the probe itself.
