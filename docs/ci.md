# CI Guide

This document describes what the `CI` workflow checks and when each job runs.

## Local follow-up — 2026-11-27

The [SSD Gradle repair and screen-polish report](design/gradle-and-screen-polish-2026-11-27.md)
supersedes the recent local missing-plugin/configuration-keystore blockage for the documented
SkyOS CLI entry point. Use `bash scripts/gradle_local_ssd.sh` from the mounted SSD checkout:
it selects a project-specific external user home, project cache and temporary directory.
Existing plugin/SDK versions and configuration-cache enforcement remain unchanged.

Android Debug Kotlin compilation succeeded, followed by two successful offline runs; the last
explicitly reused the configuration cache. The full local source runner passed 102 unique checks
and all ten Apple localization files/privacy-manifest syntax checks. These are local evidence,
not GitHub Actions, functional tests, signed store artifacts or device acceptance. iOS changes
in this follow-up were syntax-parsed, not fully built. The SDK XML v3/v4 warning remains open.
Other projects and IDE profiles were not globally reconfigured; a plain wrapper invocation may
still select the old default cache unless the same external user home is supplied.

## Historical evidence — 2026-11-01

The current pre-update hygiene checkpoint is documented in
[preupdate-hygiene-2026-11-01.md](preupdate-hygiene-2026-11-01.md). It records local checks
of the SSD workspace, not a new GitHub result or release approval:

- 57 unique static source guards, including FAQ, operating-cost-policy and reminder delivery.
  The runner rejects duplicate registration. Apple resource/plist syntax is additionally checked
  on macOS; the cross-platform source runner does not claim those Apple checks ran on Linux.
- 80 production backend modules parsed by the packaged syntax checker. `build`, `lint` and
  `check:syntax` use that same implementation; none is an ESLint or behavioral/security test.
- Successful local iOS Debug compilation for a generic device, and Android Debug/AndroidTest
  Kotlin plus Shared host/metadata compilation, Detekt and a fresh zero-finding Android lint report.
  Compiling or statically analyzing test sources does not execute their test cases.
- No functional test suite, emulator, model request, real message/payment, SDK installation or
  cloud change was run in that hygiene checkpoint. SwiftLint and ShellCheck were unavailable
  locally and were not installed; compiler/lint/syntax checks must not be labelled as those tools.

The separate SDK XML v3/v4 metadata-parser warning remains unresolved. Zero app-lint findings
do not mean a warning-free toolchain. Native UI/accessibility/zoom/keyboard behavior, runtime
compatibility, actual notification delivery, checkout return and account/role transitions still
need their own acceptance. Existing backend role, upload and privilege-projection changes are
security-sensitive and are not validated by syntax parsing alone.

Logs for that checkpoint are outside Git under
`/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/`: `preupdate-hygiene-ios.log`,
`preupdate-hygiene-android.log` and `preupdate-hygiene-static.log`.
Any later commit/push and corresponding remote result must be recorded separately for its exact
commit; the historical checkpoints below must not be read as the status of a new snapshot.

## Workflow Scope

The workflow is defined in `.github/workflows/ci.yml` and runs on:

- every pull request
- every push to `main`

Concurrency is enabled (`ci-${{ github.ref }}`), so older in-progress runs for the same ref are cancelled.

For source-only hygiene without running functional tests, installing dependencies or building artifacts:

```bash
./scripts/ci_local_gate.sh --static-only
```

`--help` is read-only. Unknown modes fail before executing any checks. The default command and
the existing `--shared-only`, `--android-only`, `--functions-only` modes are broader preflights:
they retain their documented test and/or `npm ci` behavior and need the corresponding authorization.
They are not a guarantee of identical GitHub runners, SDKs, credentials or remote CI results.
Set `SKYOS_GRADLE` to an existing executable wrapper if the local workflow uses the external SSD;
do not hardcode workstation paths in CI configuration. The source-only mode does not invoke Gradle.

The common source runner also includes the FAQ, operating-cost-policy and reminder-delivery guards.
The separate `.github/workflows/code-hygiene.yml` workflow invokes this runner on PRs and pushes;
its static result is distinct from the main workflow's build/test summary.
Backend `build`, `lint` and `check:syntax` parse `index.js` and all production `src` modules through
`functions/scripts/check-syntax.mjs`. These are **syntax checks**, not ESLint, runtime tests or
provider/security acceptance. The checker stays inside the deployed package; the repository-level
entry point delegates to it instead of maintaining a second implementation.

## Job Overview

### 1) `changes` (always)

Detects changed areas using `dorny/paths-filter@v3` and exports booleans:

- `shared`
- `android`
- `ios`
- `functions`

These outputs gate all downstream jobs.
The job also writes a short step summary with the detected booleans.

### 2) `shared-tests` (conditional)

Runs only when `shared == true`.

Command:

```bash
./gradlew :shared:allTests --no-daemon
```

Purpose:

- enforce KMP shared test health
- catch cross-target compile/test regressions early

### 3) `android-lint` (conditional, named "Android quality gate")

Runs only when `android == true`.

Command (see workflow for exact task list):

```bash
./gradlew :androidApp:lintDebug \
  detektAll \
  :androidApp:compileDebugKotlin \
  :androidApp:compileDebugAndroidTestKotlin \
  :shared:compileAndroidHostTest \
  :shared:compileCommonMainKotlinMetadata \
  --no-daemon
```

Purpose:

- enforce Android lint and detekt static analysis
- compile debug + AndroidTest Kotlin to catch API drift
- ensure shared metadata compilation remains valid for Android integration

Artifacts:

- uploads `androidApp/build/reports/lint-results-debug.*` on every run (`if: always()`)
- retains diagnostic archives for seven days; an upload/quota failure produces a warning,
  not a false quality failure. Lint, Detekt and compilation remain blocking.

### 4) `ios-build` (conditional)

Runs only when `ios == true`.

Command:

```bash
xcodebuild -project "Skydown App.xcodeproj" -scheme "Skydown App" \
  -destination "generic/platform=iOS Simulator" -configuration Debug \
  -sdk iphonesimulator -quiet CODE_SIGNING_ALLOWED=NO build
```

Purpose:

- catch Swift compile failures on pull requests that touch the Xcode project

### 5) `functions-tests` (conditional)

Runs only when `functions == true`.

Commands (in `functions/`):

```bash
npm ci
npm run build
npm test
```

Purpose:

- `npm run build` delegates to `functions/scripts/check-syntax.mjs`, which parses `index.js`
  and production `src` modules (80 at the 2026-11-01 checkpoint), without loading Firebase/providers
- enforce backend test health for Firebase Functions and Firestore/Storage rules (emulator)

### 6) `ci-summary` (always)

Runs with `if: always()` after all gates and writes a compact summary to the workflow UI:

- changed-area booleans (`shared/android/ios/functions`)
- resulting job outcomes (`success/skipped/failure`) for `shared-tests`, `android-lint`, `ios-build`, and `functions-tests`

The summary also fails if change detection fails or a prerequisite fails/is cancelled.
Unchanged-area jobs may be skipped. A green summary must not conceal a red prerequisite.

## Path Filters

Current filter rules:

- `shared`:
  - `shared/**`
  - `build.gradle.kts`
  - `settings.gradle.kts`
  - `gradle/**`
  - `gradle.properties`
- `android`:
  - `androidApp/**`
  - `shared/**`
  - `build.gradle.kts`
  - `settings.gradle.kts`
  - `gradle/**`
  - `gradle.properties`
- `ios`:
  - `Skydown App/**`
  - `Skydown App.xcodeproj/**`
  - `Skydown AppTests/**`
  - `Skydown AppUITests/**`
- `functions`:
  - `functions/**`
  - `firestore.rules`
  - `storage.rules`
  - `firestore.indexes.json`
  - `firebase.json`
  - `firebase.ai-stream-test.json`

## Practical Notes

- If a job is skipped, that is expected when its area was not touched.
- When changing build logic (`gradle*`, root build files), both `shared` and `android` gates can trigger.
- Keep commands in CI aligned with local release/readiness scripts when adding new quality gates.

## Local Usage

Choose the local gate scope deliberately. For the current source-hygiene-only workflow:

```bash
./scripts/ci_local_gate.sh --static-only
```

The broader preflights below compile and/or run tests; the Functions mode also uses `npm ci`.
They require the corresponding operator authorization and are not interchangeable with static-only:

```bash
./scripts/ci_local_gate.sh
./scripts/ci_local_gate.sh --shared-only
./scripts/ci_local_gate.sh --android-only
./scripts/ci_local_gate.sh --functions-only
```

Use `--help` to inspect the supported modes without starting checks. Local success does not
establish a successful GitHub run, paid-runner availability, branch protection or a release-ready
application. A commit/push, installation, store upload and server deployment are separate operations.

### Local source hygiene — 26 December 2026

- The AI funding guard now follows the text callable into `functions/src/ai/text-callable.js`: the server-selected free gateway skips monetary reservation, while Vertex text must be admitted and reserved before generation. The guard checks injection of the reservation amount, the operator vs. revenue-funded split and the shared transaction for reservation and usage. No production budget, pricing or provider settings changed.
- Direct Chat delivery feedback is a separate component on iOS and Android. Retry remains tied to an unconfirmed delivery and stays disabled while busy. The iOS AI overview now delegates its quota notice and usage card. The existing composer and overview line limits are unchanged; the extracted files have their own limits.
- Verification scope: local `--static-only` gate and Swift syntax parsing. This is not a signed build, UI/device acceptance or evidence of live billing behavior. No install, push or deployment.

## Yotta repair checkpoint — 2026-10-30

Starting source: main `3eee73b4`. The evidence below records local pre-push checks;
a remote result must be confirmed for the actual pushed commit. Neither local nor
remote CI is a deployment, installation or release approval.

Fixed Android findings: the notification dispatcher explicitly handles permission
revocation between checking and posting; Settings reads the language through
LocalConfiguration so configuration changes invalidate its presentation. No lint
suppression, enlarged baseline or disabled Detekt rule.

Backend test contracts now follow the existing implementation: eight delegated
callables are composed with their real factories and must reject missing App Check
before data/provider IO; legacy Shopify endpoints remain owner-gated retirement
errors without provider secrets or sync; the artist guard includes approved Adnan
and J3r-ry identities. The legacy briefing opt-in must not bypass identity protection.
Checkout financial fixtures use actual readiness/shipping helpers and valid source
boundaries. Additional tests cover missing fee readiness and multi-piece supplier shipping.
No production backend, payment or Firestore Rules behavior changed.

The inventory concurrency emulator case uses the real persistence module and Admin
transactions against an explicitly localhost-only demo project, rather than slicing
an obsolete function from index.js. Two simultaneous orders must produce one order,
one financial record and zero remaining stock. The owner Rules test now correctly
requires all direct client status/payment writes to be denied: fulfillment uses the
authorized server path, not a client-side exception.

Verification performed:

- `npm run test:node`: 74/74 passed (local Node 24.21.0; GitHub uses Node 22).
- Targeted `security.rules.test.js` with name pattern
  `Orders|Einkaufskosten|gleichzeitige Bestellungen`: 4/4 passed in Firestore/Storage
  emulators for `demo-skydown`. Expected PERMISSION_DENIED output proves denied cases.
  This is not the complete emulator suite or a production transaction test.
- Exact Android CI task list above, with `--offline --no-daemon`, succeeded from
  the Yotta workspace. Lint XML: zero errors/fatal findings, 286 warnings and five hints.
  Both Debug and AndroidTest Kotlin compilation and Detekt succeeded;
  `:shared:compileKotlinMetadata` was requested but Gradle skipped that task.
- Device-free static quality checks, backend/test syntax, whitespace checks and CI
  YAML/gate placement passed. Five local summary-script scenarios verified success,
  Android failure, backend failure, cancellation and failed change detection.
- No installed app, provider call, live Rules/Functions change or real purchase.
  No complete GitHub/shared-allTests/Node-22/device acceptance inferred.

Storage follow-up: an old root-Gradle rule redirected every macOS `/Volumes/`
checkout onto the internal disk. It now checks filesystem type: native APFS/HFS
keeps project build outputs on the SSD; the legacy non-native sidecar isolation
remains. Actual final report: `androidApp/build/reports/lint-results-debug.html`
under the Yotta-backed APFS workspace. The first local run's obsolete internal
build cache was removed after checking no files were in use; its diagnostic XML
was preserved on the SSD outside the repository.

The fresh cache's bootstrap initially attempted JDK provisioning even with Gradle
offline mode because the IDE ships JBR 25 while this project requires JetBrains 21.
That attempt was stopped, the existing JDK 21 reused/copied to SSD, and its incomplete
download removed. The external `gradle-skyos` starter now prefers that existing SSD
toolchain. Framework/toolchain versions were not upgraded. Global cache originals
remain for other projects; no account credentials or user media removed.

GitHub reported exhausted account artifact storage in the old run. This repository
had only one listed lint archive (73007 bytes); no archives were deleted and no paid
storage was enabled. Seven-day retention reduces future accumulation but does not
clear account-wide usage. Existing AGP/KMP migration and other lint warnings remain
separate work; a new remote CI result requires committing/pushing this source.

### Actual push and subsequent local-only work

Repair commit `97cd0aac` was pushed to main via the existing authenticated SSH
connection. The HTTPS credential lacked workflow scope; no permissions were
expanded. GitHub run 41090059377 failed before starting any runner because of the
account billing/usage block. This was not an executed code/test failure or a green
remote result. The owner explicitly requests no paid activation or further CI
starts; subsequent work remains local, without pushing.

The first local Android follow-up reduced warnings from 286 to 280, with zero
errors and five hints unchanged. All five FrequentlyChangingValue warnings and
the InlinedApi warning are resolved. Chat now observes a derived near-latest
boolean instead of recomposing/restarting its marker-clearing effect on every
scroll offset. Arrival-time scroll decisions still read the live list state in
the existing effect. Shop parallax reads offsets in graphicsLayer, without
continually animating a moving target; Reduce Motion disables extra translation.
The notification permission button explicitly guards API 33 at the launch point.
No new listener, request, server call, message status or business rule.

Verification: offline lintDebug, detektAll, compileDebugKotlin and
compileDebugAndroidTestKotlin succeeded (75 tasks), plus device-free static
quality checks and diff whitespace. No functional tests were run for this
follow-up; no device/screenshot/performance or iOS parity claim. Modified source
is uncommitted locally on Yotta. Remaining warnings predominantly concern
translations/typography; they are not suppressed or automatically corrected.

### Android warning cleanup (local only)

The next local checkpoint on 2026-10-30 reduces **280 lint warnings to 5** and
five hints to zero, with zero lint errors. This is not a remote CI result or
a complete application/translation/security acceptance.

- Compose: `modifier` is the first optional argument in five components;
  five numeric states use primitive state holders. Cart layout uses window
  container dimensions rather than configuration screen width. Existing
  component callers and AndroidTest sources compile after the API cleanup.
- Notification lifecycle: the coordinator stores and accepts `Application`;
  Activity and messaging-service entrypoints pass their application explicitly.
  No Activity/Service instance can be retained by that field. No notification
  quota, token sync, event authorization or server setting changed.
- Resources: corrected 71 affected Portuguese/Spanish UI labels and explanatory
  texts, plural quantities in five locales, typography and translation metadata.
  Removed nine identical app-name overrides and ten unused Shopify loading
  toasts; the canonical brand label and own-catalog business flow are unchanged.
  This does not assert full localization: other existing English fallbacks remain.
- Six verified byte-identical bitmap copies were removed, with their resource
  IDs preserved by aliases in `values/brand_resource_aliases.xml`. Original
  standard/brand bitmaps and adaptive icon XML remain. Deleted copies are
  recoverable from Git; no user media, project or live catalog was deleted.
- Exactly 39 resource-scoped lint exclusions document false positives:
  ASCII URL/key/code examples retain their existing punctuation (34 entries),
  and five Spotify artist-ID examples retain `uXC1`, not lint's suggested
  `uXC!`. These are narrow `tools:ignore` attributes, not blanket severity
  changes or a baseline. Do not count them as runtime defect fixes.

Final offline `:androidApp:lintDebug detektAll :androidApp:compileDebugKotlin
:androidApp:compileDebugAndroidTestKotlin` succeeded: 75 tasks, 59 seconds.
`node scripts/check_device_free_quality.mjs`, format-placeholder comparison
against HEAD and `git diff --check` passed. No functional/emulator/device tests
were run. Build/cache outputs stay in the SSD workspace; installed SDKs are
read from their existing location. No push, new GitHub run, installation,
deployment, paid activation or iOS UI change.

Remaining lint warnings, intentionally not hidden:

1. Four `Typos` findings in Portuguese resources containing existing German
   legal copy: `legal_readme_s1_body`, `legal_readme_s6_body`,
   `legal_privacy_s2_body`, `legal_tos_s3_body`. All four source entries are
   unchanged against HEAD. Review legal meaning and translation as a separate
   task instead of applying Portuguese accents inside German prose.
2. One `OldTargetApi` finding at target SDK 36. Target/compile SDK and AGP/KMP
   migration require separate compatibility planning; versions were not bumped
   to silence lint. Other build-tool migration debt is not covered by this count.

Source is still uncommitted locally on Yotta; published main remains `97cd0aac`.

### Studio follow-up and API 37 readiness

The subsequent 2026-10-30 checkpoint promotes the existing Studio navigation
action on both native platforms: after the music heading, before artist
selection, outside the empty-search conditional. It appears once, uses a short
localized Studio label, a mixer icon and filled brand styling, with a separate
wrapping service description. The callback and `music.studio.open` identifier
are unchanged. No new requests, listeners, booking action or permission.
The existing artist regression guard now checks ordering, uniqueness and
prominent/localized source wiring; this is not a rendering/interaction test.

The four Portuguese help/legal entries listed above are now translated from the
existing German source; their formatting placeholders are unchanged. This is
not a review of legal accuracy, ownership claims or privacy implementation, and
does not assert that the remaining locale catalog is completely translated.

Offline lint, Detekt and Debug/AndroidTest compilation succeeded: 75 tasks,
1m11s. Final lint contains only one `OldTargetApi` warning, zero errors and zero
hints. Device-free static checks, the updated Studio guard and whitespace checks
passed. `xcrun swiftc -frontend -parse` accepts the modified MusicView.swift;
this is syntax verification, not a full iOS typechecked build. No functional,
emulator, device, screenshot or performance acceptance was run.

SDK readiness findings (research checked 2026-10-30):

- Local platform metadata: Android 17/API 37.0, revision 2, no preview codename;
  API 36 remains installed. [AGP 9.1.1 supports API 37.0](https://developer.android.com/build/releases/agp-9-1-0-release-notes).
  Existing Gradle/AGP/JDK versions therefore need not be raised just for the SDK.
- [Android's migration setup](https://developer.android.com/about/versions/17/setup-sdk)
  separates compile-SDK preparation from opting into target-SDK behavior. Default
  compile/target remained 36 at this readiness checkpoint; no platform packages
  or toolchain were installed. The subsequent migration is recorded below.
- Before target 37: review app and third-party SDK compatibility, media
  start/resume/background lifecycle, adaptive layouts and rotation, auth/payment
  redirects and sharing. [Target-specific changes](https://developer.android.com/about/versions/17/behavior-changes-17)
  include local-network permission and certificate-transparency behavior.
  [All-app changes](https://developer.android.com/about/versions/17/behavior-changes-all)
  also cover audio lifecycle and keyboard restoration. These are compatibility
  risks, not observed device failures. Do not add broad permissions or turn off
  security protections as a workaround.
- Next isolated migration: compile with installed SDK 37, resolve source/lint
  regressions, then evaluate target 37 against the listed flows. A successful
  build alone does not complete runtime compatibility acceptance.

Changes remain uncommitted on Yotta. No push, remote CI start, installation,
production write or paid activation; GitHub still contains `97cd0aac`.

### API 37 source migration (local only)

On 2026-10-30 the owner explicitly authorized the remaining target-SDK migration,
still without pushing or installing. App and shared Android compile SDK are now
37, and the app target SDK is 37. Minimum API 26, version 1.0.7/10059, toolchain
versions and release signing configuration are unchanged. The existing local
SDK platform was used, with SDK package auto-download disabled in verification.
No TargetApi baseline/suppression, permissive networking or new permission added.

Focused compatibility changes:

- Intro playback follows a STARTED-or-higher lifecycle and pauses when hidden;
  preparation no longer enables eager autoplay. Existing completion/error/fallback
  handling remains. The fallback timer is not a device lifecycle acceptance.
- Artist previews stop and clear their active selection on ON_STOP. Both preview
  and hero URL effects gate playback on visibility. Returning to an unchanged
  hero URL reuses the existing media item rather than resetting it; this avoids
  an unconditional new prepare, not a guarantee of zero provider network reads.
- Two deprecated external-link icons use AutoMirrored variants. Static playback
  guards cover the new focused lifecycle/source contracts, not all app players.

[Android 17 target behavior](https://developer.android.com/about/versions/17/behavior-changes-17)
motivates the audio and adaptive-layout review; the existing manifest has no
foreground media service or orientation/resizing opt-out. No background audio
service, LAN discovery or bypass of platform protections was added. Third-party
SDK, network, audio and large-window runtime compatibility remains unaccepted.

Verification of the final source snapshot: offline Debug/Release lint, Detekt,
Debug/AndroidTest/Release Kotlin compilation succeeded, 120 tasks (23 executed,
97 up-to-date), 3m56s. Both XML lint reports contain zero errors, warnings and
hints; `OldTargetApi` is absent without suppression. Debug and Release merged
manifests confirm target 37/minimum 26. Device-free static checks, focused media
source guards, source/release-identity comparison and `git diff --check` passed.
This is not a signed/packaged release, full iOS build or runtime acceptance.

Exact final command (with existing SDK/JDK and SSD Gradle home selected by the
external starter):

```sh
env ANDROID_HOME=/Users/yangd.nashblank/Library/Android/sdk \
  ANDROID_SDK_ROOT=/Users/yangd.nashblank/Library/Android/sdk \
  /Volumes/SkyOS-Workspace/gradle-skyos --offline --no-daemon \
  -Pandroid.builder.sdkDownload=false \
  :androidApp:lintDebug :androidApp:lintRelease detektAll \
  :androidApp:compileDebugKotlin :androidApp:compileDebugAndroidTestKotlin \
  :androidApp:compileReleaseKotlin
```

Final build log is kept outside Git under
`/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/api37-final-build.log`.
No push, remote CI start, SDK installation, app installation, cloud deployment,
live messages/payments or paid activation. Main HEAD remains `97cd0aac`, with
this source follow-up uncommitted on Yotta.

Operator follow-up, before any release: exercise intro/background/return, artist
preview and hero pause/resume, audio focus/headphone changes, large-window/rotation
and chat keyboard, auth/Spotify/checkout redirects, and real SDK/TLS behavior
in an appropriate test environment. Do not use actual payments or production
mutations as a substitute for a controlled acceptance plan. No device/emulator
functional tests were run in this task.

Existing AGP built-in-Kotlin/new-DSL and KMP legacy-plugin migration messages,
plus the SDK XML metadata-version tooling warning, are separate debt. A zero
Lint count must not be presented as a warning-free toolchain or release approval.

### AGP/KMP plugin migration (local only)

Source checkpoint, 2026-10-30: the application now uses AGP's built-in Kotlin
and new DSL. Removed the module/root Kotlin-Android plugin declarations and
`android.builtInKotlin=false` / `android.newDsl=false`. Shared now applies
`com.android.kotlin.multiplatform.library`, with its Android configuration under
`kotlin.android`. AGP 9.1.1, Kotlin tooling 2.3.20, Gradle 9.3.1, SDK 37/minimum
26, app 1.0.7/10059 and signing configuration remain unchanged. No source moves
were required: shared has only common Kotlin sources, with no legacy Android
Java/resources/build variants to migrate.

Basis: [Google's built-in Kotlin migration](https://developer.android.com/build/migrate-to-built-in-kotlin?hl=en)
and [Android-KMP library migration](https://developer.android.com/kotlin/multiplatform/plugin).
The new shared library has a single Android variant. Host tests are explicitly
enabled with `withHostTestBuilder {}.configure {}`; no blanket disabling of tests
or warning suppression. No new device-test configuration was needed because
shared has no device-test sources.

Verification of model and task wiring (offline, no configuration cache for this
inspection only):

- Host compilation includes `androidHostTest` and `commonTest`. All five existing
  test files appear and their class files were compiled in the final build.
- iosArm64, iosSimulatorArm64 and iosX64 retain `Shared`, `isStatic=true`.
- `allTests` still includes Android host and existing Apple tests. Apple debug
  framework link tasks remain available. A `--dry-run` inspected these graphs;
  all SKIPPED lines here mean dry-run, not successful test execution or linking.
- The read-only inspection script/log are under the SSD diagnostic directory,
  `inspect-kmp-migration.gradle` and `agp-kmp-model-check.log`. No native compiler,
  simulator or application was installed. No full Apple binary build was run.

CI and `scripts/ci_local_gate.sh` now compile the shared host tests and call
`compileCommonMainKotlinMetadata` instead of the old, skipped
`compileKotlinMetadata` task. The existing shared `allTests` job is retained.
These workflow changes are local files only: no GitHub run or remote mutation.
AppleDouble cleanup also covers `compileAndroidMain`, `compileAndroidHostTest`
and `bundleAndroidMainClasses…`, preserving the external-filesystem protection
with the new task names. APFS build outputs remain on Yotta.

Initial diagnostics found an obsolete guessed compile-task name and then four
uncached iOS dependency metadata jars when enabling real common compilation.
No tests ran during those failures. The public metadata dependencies were filled
once using the existing versions; no SDK/toolchain installation or provider/API
activation. The final verification ran entirely offline with SDK auto-download
disabled and the ordinary configuration cache enabled:

```sh
env ANDROID_HOME=/Users/yangd.nashblank/Library/Android/sdk \
  ANDROID_SDK_ROOT=/Users/yangd.nashblank/Library/Android/sdk \
  /Volumes/SkyOS-Workspace/gradle-skyos --offline --no-daemon \
  -Pandroid.builder.sdkDownload=false \
  :androidApp:lintDebug :androidApp:lintRelease detektAll \
  :androidApp:compileDebugKotlin :androidApp:compileDebugAndroidTestKotlin \
  :androidApp:compileReleaseKotlin :shared:compileAndroidHostTest \
  :shared:compileCommonMainKotlinMetadata
```

Result: **BUILD SUCCESSFUL, 73 tasks, 2m29s**, configuration cache stored.
Android Debug/Release lint reports have zero findings. Detekt, all requested
compilation tasks, device-free static checks, workflow YAML parsing, shell syntax
and `git diff --check` passed. Log: SSD diagnostic directory
`agp-kmp-final-build.log`. Shared no longer has the old variant-specific standalone
lint tasks: the Android app reports are not a claim of standalone shared-source
Lint coverage; shared is checked through Detekt, source/model checks and actual
host/metadata compilation.

AGP/KMP migration warnings are absent in both fresh configuration and the final
build log. The separate SDK XML v3/v4 metadata-parser warning remains visible;
its origin/tooling update is not resolved or hidden by this migration. No global
warning-mode suppression. No functional/security/device test, signed release,
iOS app acceptance, installation, push, store upload or production change.
Working source stays uncommitted on Yotta; published main remains `97cd0aac`.
