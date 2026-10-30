# CI Guide

This document describes what the `CI` workflow checks and when each job runs.

## Workflow Scope

The workflow is defined in `.github/workflows/ci.yml` and runs on:

- every pull request
- every push to `main`

Concurrency is enabled (`ci-${{ github.ref }}`), so older in-progress runs for the same ref are cancelled.

For local preflight parity, use:

```bash
./scripts/ci_local_gate.sh
```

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
  :shared:compileKotlinMetadata \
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

- `npm run build` runs `node --check index.js` (syntax / parse errors)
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
  - `Skydown AppUITests/**`
- `functions`:
  - `functions/**`

## Practical Notes

- If a job is skipped, that is expected when its area was not touched.
- When changing build logic (`gradle*`, root build files), both `shared` and `android` gates can trigger.
- Keep commands in CI aligned with local release/readiness scripts when adding new quality gates.

## Local Usage

Use the local gate script to mirror CI checks before pushing:

```bash
./scripts/ci_local_gate.sh
```

Optional focused runs:

```bash
./scripts/ci_local_gate.sh --shared-only
./scripts/ci_local_gate.sh --android-only
./scripts/ci_local_gate.sh --functions-only
```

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
