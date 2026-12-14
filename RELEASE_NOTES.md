# Release Notes - Skydown 1.1.0 Alpha

## 2026-12-14 — first 1.1.0 store alpha candidate

- iOS and Android: `1.1.0`, build/version code `10062`.
- `10061` is the earlier build checkpoint; the entry below is historical.
- The candidate includes the chat, artist hero and onboarding modularization, updated static guards,
  and disabled persona selection. Ordinary Godai images remain supported; device acceptance is pending.
- Apple: prepare a signed candidate. Google Play: closed-test track only until production access is granted.
- No Store upload, review submission or publication is implied by this source checkpoint.

## 2026-12-04 Skydown 1.1.0 Alpha

Source identity:

- iOS: `1.1.0` build `10061`
- Android: `1.1.0` versionCode `10061`
- GitHub: tag `v1.1.0-alpha` (pre-release) on `main`
- Predecessors: iOS `1.0.6` public in the App Store, `1.0.8` / `10060` in TestFlight and the
  Google Play closed Alpha track

"Alpha" is the GitHub release name only. The App Store accepts numbers only, so the store
version is `1.1.0`.

User-visible changes since `1.0.8`:

- New brand: the app is called **Skydown** on iOS and Android and has a new Skydown skyline
  icon. App texts, legal texts, consent texts and the website use Skydown. ZweiZwei stays the
  music content within the app.
- Unified AI chat with clean history, delete single or all chats, start chips, voice dictation
  and a rap co-writer.
- Faster chats and more stable AI answers (instant chat list from the device cache, partial
  answers are kept).
- Calmer interface: flatter account, settings, order and chat surfaces, a shared toolbar with
  overflow menu, and texts in all ten languages.
- New arrival: the enter button responds right away, and a short fade replaces the circle
  reveal and the intro video.
- Liquid Glass on iOS and Material 3 Expressive (stable 1.5.0) on Android.

Engineering:

- Firebase and AI cost reductions (audit waves 1-3), bounded Home reads and a shared video
  catalog listener.
- Faster Home track selection (about 140 ms to about 14 ms on iPhone 16 Pro, release build).

Verification status:

- Static checks `scripts/check_*.mjs`: passed (only `check_apple_sandbox_signed_artifact`
  needs a signed artifact).
- iOS simulator debug build and Android `assembleDebug`: passed.
- Test suites not run. Android acceptance happens in the emulator (owner decision).
- Not done here: archive, store upload, deploy of website and functions, and the store name
  and icon change in the consoles.

# Earlier: Release Notes - 1.0.5 Candidate

## 2026-08-10 YouTube and documentation candidate

Current source identity:

- iOS: `1.0.5` build `10053`
- Android: `1.0.5` versionCode `10046`
- Public Apple predecessor: `1.0.4`

User-visible changes:

- clearer YouTube video cards, thumbnail handling and metadata presentation
- more reliable in-app playback with an external YouTube fallback when embedding is unavailable
- complete owner/admin link workflow for creating, validating, editing, publishing/hiding,
  featuring and deleting entries
- no YouTube video-file upload to Firebase Storage
- retained six-artist catalog with canonical Dangu alias handling

Engineering and handover changes:

- refreshed release identity after Apple published version `1.0.4`
- expanded YouTube URL/presentation tests on iOS and Android
- added comprehensive buyer, technical due-diligence and transfer documentation
- documented exact direct framework versions, external systems, security boundaries, rights and
  operational risks without exposing secrets

Verification status:

- release identity for iOS `10053` / Android `10046`: passed on 2026-08-10
- Android Debug Kotlin compilation and unit tests: passed on 2026-08-10
- Functions syntax and sequential Node tests: passed, 39/39 on 2026-08-10
- documentation links, whitespace and `git diff --check`: passed on 2026-08-10
- iOS generic device Debug build: passed for the YouTube code before the version/documentation update;
  a fresh post-bump verify run was stopped after prolonged external-USB I/O and must be repeated
- Firestore/Storage emulator tests: unchanged rules previously passed; today's repeat did not start
  because the cleaned Firestore emulator download did not complete and must be repeated
- archive/signing, store upload, device smoke and public release: not yet performed for `1.0.5`

## Historical 1.0.0 release line

## 2026-05-17 premium production calculator rollout

Current prepared client identity:

- iOS: `1.0.0` build `10033`
- Android: `1.0.0` versionCode `10038`

What changed for this rollout increment:

- Added the premium Video production calculator to the release candidate with business/private client paths, live gross pricing, quote breakdowns, consultation CTA, and production-ready request payloads.
- Android calculator UX hotfix: each sheet open now starts fresh at the private/business context step, and the entry/segment rows expose approachable starting budgets instead of resurfacing an old high-scope state.
- Refined the support/request path so production consultation and support inquiries use a consistent callable-backed submission model.
- Repaired Firebase App Check debug-token registration for local/release QA by sending the proper Google Cloud quota project header.

Verification status:

- Release identity check: pass (`./scripts/release_identity_check.sh`, 2026-05-17)
- Android release gate: pass (`./scripts/android_release_gate.sh`, versionCode `10038`, AAB/APK rebuilt 2026-05-17 15:10 CEST)
- Android Play validate-only: pass (`fastlane android validate_android_internal`, 2026-05-17 15:13 CEST)
- Android Play internal upload: pass (`fastlane android upload_android_internal`, draft, versionCode `10038`, 2026-05-17 15:27 CEST)
- Android Play AAB SHA-256: `2e36f25d5f590b2fac5fc9c8adf05d3fc7873943336cddd3e50a61dbf5e6f26f`
- Android QA APK SHA-256: `4a81096fadbf11ee6e2d7286110a9571d4fbcafc4fa856501c13f8715d50097d`
- Previous Android `10037`: release gate, Play validate-only, and Play internal draft upload passed on 2026-05-17, but it is superseded by the calculator UX hotfix.
- iOS unit tests: pass (`xcodebuild test -skip-testing:"Skydown AppUITests"`, 11 tests, 2026-05-17 14:37 CEST)
- iOS store smoke: pass (`testInstalledStoreBuildCoreNavigationSmoke`, 2026-05-17 14:51 CEST)
- iOS archive/upload: pass (`build/ios/22kydwn-1.0.0-10033-20260517.xcarchive`, App Store Connect upload succeeded 2026-05-17 14:44 CEST)

## 2026-05-07 premium music artist rollout

Current prepared client identity:

- iOS: `1.0.0` build `10028`
- Android: `1.0.0` versionCode `10031`

What changed for this rollout increment:

- Added new 22 artist `DANGU61` and enforced canonical artist ordering across iOS and Android.
- Unified music-hub social entry behavior so artist links consistently expose artist page + Instagram entry points.
- Added owner CRUD for artist pages and in-page artist rename flows on both platforms.
- Aligned premium feedback language for artist add/save/rename/delete actions.
- Updated internal README and public README mirror with the latest rollout and music artist-management status.

Verification status:

- Production data guard tests: pass (`node --test functions/tests/production-real-data-guard.test.js`)
- Android compile gate: pass (`./gradlew :androidApp:compileDebugKotlin`)
- iOS simulator compile check: pass (`xcodebuild -project "Skydown App.xcodeproj" -scheme "Skydown App" -configuration Debug -destination "generic/platform=iOS Simulator" build`)

## 2026-05-07 Premium rollout candidate

Current prepared client identity:

- iOS: `1.0.0` build `10027`
- Android: `1.0.0` versionCode `10030`

What changed since the previous store-review candidate:

- Premium brand system added across shared KMP UI, Android surfaces, and iOS settings/admin controls.
- Tokenized color, spacing, typography, radius, elevation, button, card, input, empty, loading, and motion patterns documented for maintainable rollout.
- Public README mirror synchronized with the premium positioning and transparency model.

Verification status:

- Release identity check: pass (`./scripts/release_identity_check.sh`, 2026-05-07)
- iOS archive/upload: pass (`build/ios/22kydwn-1.0.0-10027-20260507.xcarchive`, App Store Connect upload succeeded 2026-05-07 09:13 CEST)
- iOS simulator compile check: pass (`xcodebuild ... CODE_SIGNING_ALLOWED=NO build`, 2026-05-07)
- Android release gate: pass (`./scripts/android_release_gate.sh`, versionCode `10030`, AAB/APK rebuilt 2026-05-07 09:07 CEST)
- Android Play AAB SHA-256: `5a74d34c3850825b547de25561eebca3d2d518978f5bb8c52400ba53031677a9`
- Android QA APK SHA-256: `4cfd7b578d1f19977a62076fd3121010cdc2f7d8cbd25d7b8a66ac997be1de07`
- Store upload: iOS build `10027` uploaded; Android versionCode `10030` upload blocked locally because `SUPPLY_JSON_KEY` is not set.

## 2026-05-05 store review candidate

## What was finalized

- Connected Meta-backed Instagram/Facebook social analytics server-side without exposing tokens to clients.
- Refreshed release-facing Legal/Privacy/Terms dates to `5. Mai 2026` across iOS, Android, Functions, and static site fallbacks.
- Verified the current Meta Graph token against Instagram Business Discovery, the connected Instagram Business account, and the Facebook Page.
- Deployed Shopify sync/list functions with the required Admin API secret binding so deleted Shopify collections prune from the UI.
- Refreshed app/logo assets and release documentation for the next iOS/Android rollout.
- Hardened real-data paths for social analytics, Shopify collections, and Founder Briefing artist context.
- Deployed `createFounderBriefingFromWorkflow` to Firebase project `skydown-a6add` (Cloud Functions 2nd gen, `us-central1`).
- Fixed Android static analysis failure by removing an unused `ProfileScreen` parameter and call-site argument.
- Fixed Firestore rules test breakage caused by unsupported list-wide predicate usage and restored passing rules test coverage.
- Re-ran local quality gates across shared, Android, and Functions modules until all checks passed.
- Verified iOS release build with Xcode on simulator destination (`iPhone 17`).

## Verification summary

- Shared tests: pass (`:shared:allTests`)
- Android checks: pass (`:androidApp:lintDebug`, `detektAll`, `:shared:compileKotlinMetadata`)
- Android release gate: pass (`./scripts/android_release_gate.sh`, versionCode `10026`, AAB/APK rebuilt 2026-05-05 18:30 CEST)
- Google Play internal upload: pass (`fastlane android upload_android_internal`, draft, versionCode `10026`, 2026-05-05 18:33 CEST)
- Functions checks: pass (`npm run build`, `npm test`, Firestore+Storage emulator rules tests)
- iOS build: pass (`xcodebuild ... -configuration Release ... build`)
- iOS App Store Connect upload: pass (`xcodebuild -exportArchive`, build `10024`, package processing started 2026-05-05 18:57 CEST)
- Backend live config: pass (Meta OAuth token live, Shopify sync/list functions deployed with Admin secret, legal content date live at `5. Mai 2026`)

## Release-impacting notes

- Cloud Function URL:
  - `https://us-central1-skydown-a6add.cloudfunctions.net/createFounderBriefingFromWorkflow`
- Firebase secrets required for this deployment were provisioned:
  - `AGENT_RUN_CALLBACK_SECRET`
  - `SKYOS_WORKFLOW_SECRET`

## Known non-critical follow-up

- `functions` local install emits `EBADENGINE` warnings on Node `v24` because `functions/package.json` declares Node `22`; deployment/runtime target remains Node `22`.
