# 22kydwn Release Checklist

Use this checklist for every release candidate. 22kydwn is only release-ready when product behavior,
trust paths, backend authority, branding, and support readiness all line up at the same time.
Single source of truth for live release state is `docs/release/store-upload-runbook.md`.

## Current RC Snapshot

### Update preparation — 2026-10-16

Existing Apple app update: public 1.0.4 → source 1.0.5 (10053), same `com.skydown.ios`.
The shop remains closed by owner decision; invoice automation is deferred. Release build/archive
and authorized Apple binary upload succeeded on 2026-10-16; processing/selectability still needs
confirmation. Three third-party gRPC-family dSYM upload warnings remain. No cloud rollout or review
submission/public release was performed. GitHub checkpoint
`a1386c0f` includes unwired backend drafts and is not a release approval. See the updated runbook
and `docs/release/ios-update-preparation-2026-10-16.md` for actual build evidence and remaining gates.

The August snapshot below is historical. In particular its direct-client Spark AI description,
old device acceptance and old remote configuration checks do not certify the October candidate.

### Historical snapshot

Status as of 2026-08-11 CEST:

- Umbrella rebrand to **22kydwn** is in code, legal, store copy, and README.
- Sub-brands: **Skydown Entertainment** (video), **ZweiZwei** (music); merch line artwork unchanged.
- Public Apple version: `Skydown x 22 1.0.4`, released on 2026-08-08 from the accepted `10052` submission.
- Current RC identity: iOS `Skydown x 22 / 22kydwn 1.0.5 (10053)`, Android `22kydwn 1.0.5 (10046)`.
- Candidate `1.0.5` retains the resilient six-artist catalog and improves YouTube cards, thumbnails,
  URL handling, playback/browser fallbacks and the complete owner/admin link-management flow.
- Candidate `1.0.5` has no signed archive/AAB, store upload, review submission or public rollout yet.
- Build `10050` remains superseded; historical `1.0.1`-`1.0.4` details live in the store runbook.
- The text Bot uses Firebase AI Logic with the no-cost Gemini Developer API path; the release owner confirmed the Firebase connection.
- The public privacy page was updated, deployed to Firebase Hosting, and live-verified for the Firebase AI Logic disclosure.
- Apple 2026 age-rating questionnaire was saved at `4+` for the 1.0.4 release; re-confirm it for 1.0.5.
- Gewerblicher Anbieter: `Nguyen Phuong Ngoc Anh (Yang D. Nash - Skydown)`.
- DSA business phone: `+49 173 1545312`.
- Store copy: `docs/store-listing.md` · Console paste sheet: `docs/release/store-console-submission-worksheet.md`.
- Repository and release documentation are private; no public GitHub mirror is part of the release flow.

Before upload:

1. `./scripts/release_identity_check.sh`
2. Fresh iOS archive for build `10053`; Android `10046` artifacts only when the Play candidate is being shipped
3. Paste store text; map screenshots to `22kydwn`
4. Device smoke: Home, AI, Agent, ZweiZwei, Skydown Entertainment video, Shop, Settings/Legal
5. Verify Apple DSA trader address, phone number and email in App Store Connect
6. Smoke-test the connected Firebase AI Logic **Gemini Developer API** path on the production candidate
7. Validate the YouTube user/admin stories and confirm no video-file upload path was reintroduced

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
- [ ] public imprint URL responds and shows the current business name, address, and email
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

- [x] at least one real iPhone smoke pass completed for the release candidate (`10048`, iPhone 16 Pro, 2026-07-29)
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
