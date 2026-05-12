# SkyOS Release Checklist

Use this checklist for every release candidate. SkyOS is only release-ready when product behavior,
trust paths, backend authority, and support readiness all line up at the same time.
Single source of truth for live release state is `docs/release/store-upload-runbook.md`.

## Current RC Snapshot

Status as of 2026-05-12 17:17 CEST: release owner confirmed the app is out. Backend
Meta/social live-data setup remains deployed, and the previous App Store Connect build `10029` /
Play versionCode `10032` uploads are superseded by the post-hardening release. Current released
client identity is iOS build `10030` and Android versionCode `10033`; Android versionCode `10034`
is completed on the Play internal track and has passed a Play-installed Samsung Fold smoke. The duplicate top `22 Music`/Zweizwei
social entry remains removed so the hub shows only the five canonical artists, AI-generated visuals
open full-screen on both platforms, and the iOS/Android settings/admin surfaces now use the premium
tokenized control system.
Post-release monitoring remains active until the store consoles show no new policy, crash,
subscription, or data-safety issues. Android versionCode `10033` has passed expanded
Play-installed navigation smoke; Android `10034` has passed local release gate, Play internal
completion, and Play-installed tester smoke; iOS build `10030` has passed installed store/TestFlight navigation smoke through a
destination-artifacts XCUITest runner.

Known open post-release gates:

- App Store Connect: confirm build `10030` status and review any warnings/messages after release.
- Google Play: internal track reports Android versionCode `10034` as `completed`, no production/beta/alpha release exists, and Samsung Fold tester smoke passed from the Play-installed `10034`. Owner approved widening, but Play API production/closed-track validation is blocked by `FAILED_PRECONDITION`; finish Play Console setup/review/country availability tasks before retrying.
- Store assets/listing: confirm uploaded iPhone, iPad, Android screenshots, and Play listing graphics are mapped as intended.
- Store URLs and legal: confirm public privacy/terms/support URLs and final legal wording in both consoles.
- QA: real-device navigation smoke is passed on iOS `10030`, Android `10033`, and Android hotfix `10034`; `10034` fixes the German Payments copy.
- Handover/ops: complete USB + Mac reset handover checklist in `docs/release/mac-reset-usb-handover.md`.

Post-release automation note:

- Google Play automated draft upload is working through Fastlane with the local Play service-account JSON; keep that key out of git and rotate it if it is ever exposed. `10034` now has tester-device smoke evidence.

## 1. Source and Hygiene

- [ ] `git status` is clean or intentionally scoped
- [ ] no generated dumps, screenshots, logs, or temp exports are staged
- [ ] no secrets, tokens, service accounts, or private keys are staged
- [ ] test-only launch flags, mock repositories, and fixture users are unavailable in release builds
- [ ] version, build number, and release notes are aligned

## 2. Build and Test

- [ ] iOS debug build passes
- [ ] Android debug build passes
- [ ] optional: `./gradlew detektAll` (fails the build on findings; see `config/detekt.yml`)
- [ ] Android public artifacts were produced with `./scripts/android_release_clean_build.sh`
- [ ] immediately before any Play upload, `./scripts/verify_android_release_artifacts.sh` passed (or Fastlane ran it via `validate_android_internal` / `upload_android_internal`)
- [ ] release build validation completed for the platform(s) being shipped
- [ ] distributed Android APK/AAB `versionCode` and `versionName` match `androidApp/build.gradle.kts` (verify script and `aapt2` re-check the APK when `ANDROID_HOME` is set)
- [ ] Functions tests pass
- [ ] Firestore and Storage rules tests pass
- [ ] localization audit has been reviewed for user-facing copy changes

## 3. Core Product Smoke

- [ ] cold launch works
- [ ] session restore works
- [ ] login and logout work
- [ ] Home opens
- [ ] AI, Agent, Music, Video, Shop, Orders, Profile, and Settings open
- [ ] empty, loading, retry, and error states are readable
- [ ] no owner/admin actions leak into normal-user flows

## 4. AI and Agent

- [ ] bot text flow succeeds or fails cleanly
- [ ] visual generation succeeds or fails cleanly
- [ ] agent execution state is understandable
- [ ] quota and membership hints are accurate
- [ ] blocked-state messaging is calm and actionable
- [ ] owner runtime changes have not broken user AI access

## 5. Commerce and Membership

- [ ] merch catalog loads
- [ ] cart updates correctly
- [ ] checkout initiation works
- [ ] order creation and refresh work
- [ ] payment confirmation path is validated if live
- [ ] membership upgrade path is visible
- [ ] restore path is visible and validated
- [ ] support path for billing and orders is visible

## 6. Settings, Legal, and Support

- [ ] legal center opens on both platforms
- [ ] Terms, Privacy, Subscription Terms, AI Usage Notice, and Imprint display correctly
- [ ] support email or support route is visible
- [ ] account deletion path is reviewed
- [ ] no broken localization keys or obvious placeholder copy remain

## 7. Owner and Admin

- [ ] role changes are still properly gated
- [ ] runtime controls load
- [ ] revenue ops and membership dashboard load if included in release scope
- [ ] kill switches and lockdown behavior are understood by the release owner
- [ ] normal users cannot reach privileged Functions or protected documents

## 8. Device Reality

- [ ] at least one real iPhone smoke pass completed for the release candidate
- [ ] at least one real Android phone smoke pass completed for the release candidate
- [ ] foldable smoke completed if foldables are in target scope
- [ ] platform-specific polish issues are accepted or fixed before ship

## 9. Analytics, Crash, and Monitoring

- [ ] analytics events critical to launch are still firing or intentionally unchanged
- [ ] crash monitoring path is active
- [ ] rollback owner knows what to watch after rollout
- [ ] support knows the current release state

## 10. Legal and Compliance

- [ ] operator details are current
- [ ] legal review status is known
- [ ] privacy disclosures match the actually enabled providers
- [ ] store metadata and subscription wording match the in-app product
- [ ] compliance blockers are documented if any remain

## 11. Go / No-Go Rule

Release should proceed only when:

- no P0 issue remains
- P1 issues are fixed or explicitly accepted by owner
- billing and restore behavior are proven on the live-intended path
- legal status is explicit
- the team knows the rollback path

If any of the above is unknown, the correct answer is `no-go`.
