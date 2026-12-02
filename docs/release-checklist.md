# 22kydwn Release Checklist

Use this checklist for every release candidate. 22kydwn is only release-ready when product behavior,
trust paths, backend authority, branding, and support readiness all line up at the same time.
Single source of truth for live release state is `docs/release/store-upload-runbook.md`.

## Current RC Snapshot

The [company release dossier](release/company-release-dossier-2026-11-06.md) assigns evidence,
responsibilities and remaining gates. The [new handbooks](handbooks/README.md) are locally
prepared and checked; documentation completion alone is not product release approval.

### Current local candidate — 2026-11-06: NO-GO

Local [payment/server follow-up](release/payment-compatibility-2026-11-06.md) now has atomic
Apple/Stripe/merch reconciliation and 162 Node / 34 emulator cases, 100 source guards and
132 parsed modules. No deployed compatibility, real provider acceptance or signed candidate
is inferred from these passes; the historical 99-guard claim is corrected there.

The [Stripe-period successor](release/stripe-period-adapter-2026-11-06.md) now passes 77 focused
Stripe cases within 232 local payment cases, 100 source guards and syntax of 133 modules.
Old/new period payloads are handled locally; actual endpoint versions and Node-22/cloud/provider
acceptance remain unverified. Earlier emulator results were not rerun in this successor.

Earlier [Apple current-status successor](release/apple-current-status-2026-11-06.md): 81 focused
Apple cases within 301 local payment cases, 101 source guards and 137 parsed modules pass.
Latest [authenticated-source successor, 2026-11-07](release/apple-status-auth-source-2026-11-07.md):
53 authentication cases within 122 Apple/342 payment cases, 101 guards and 139 parsed modules pass.
Reader is now bound in source with a function-scoped secret; actual credential/revision/rights/provider
acceptance remains missing. **Do not deploy before approval or auto-create/enable credentials.**
No live Apple call or automatic closed-app revocation processing; local Node 24 is not Cloud Node-22 acceptance.

Fresh [credential/rights preflight, 2026-11-07](release/apple-provider-preflight-2026-11-07.md) confirms
the app/Account Holder UI access; the dedicated IAP key and target secret were absent at that time.
Existing runtime metadata is Node 22, not new-code execution acceptance. Actual max instances 20
and broad runtime Editor rights remain unchanged review points. No real provider cases executed.

Later, explicitly authorized [IAP credential provisioning](release/apple-iap-secret-provisioning-2026-11-07.md)
created one dedicated key and secret version 1 with verified readback. Application `enabled` remains
`false`; the deployed function has no new binding. No IAM change, activation or deployment, no
real provider case. Credential storage is complete; runtime access and release gates remain open.

Latest [runtime access audit and activation preparation](release/apple-runtime-access-2026-11-07.md):
function/Run identity and revision match; no payload grant in the reviewed secret/project policies
or eight direct role definitions. The principal is shared by 75/76 regional functions. Do not
automatically grant it access: review a dedicated runtime first. IAM Troubleshooter returned
`SERVICE_DISABLED`, not a runtime access verdict. No impersonation, API enablement, IAM/secret
change or Apple status read. One-request provider check, activation and rollback are prepared only.

Subsequent explicitly authorized [dedicated Apple identity provisioning](release/apple-dedicated-runtime-2026-11-07.md):
one account and four-permission custom data role, conditioned on the default database, plus
Secret Accessor on the single target secret. Readback preserved unrelated grants/audit configs;
old runtime unchanged, new identity assigned to zero regional functions. No user-managed keys,
secret activation or deployment. Effective runtime/provider acceptance remains open; the
[single-read approval template](release/apple-provider-readcheck.request.template.json) is not approved or executed.

Subsequent [owner-anchor search](release/apple-owner-anchor-check-2026-11-07.md) was explicitly
authorized together with one conditional provider read. The verified canonical owner profile and
entitlement contain no Apple transaction anchor; the bounded own Apple-event query returned zero.
The condition was not met: **no Apple request or secret payload read**, not a passed acceptance case.
Confirm another specific owned test account or separately approve a sandbox purchase workflow;
do not search other customers or invent an anchor.

Next, [controlled sandbox purchase preparation](release/apple-sandbox-purchase-preparation-2026-11-07.md)
verified TestFlight build 10060 and two approved monthly Apple products read-only. Current source
performs Firebase admission/sync around StoreKit; gate endpoint remains HTTP 404. Prepare a separate
Firebase-free receipt capture client first; it is not implemented/approved here. Account creation,
installation, purchase and capture all remain unapproved in the separate empty template. Do not use
the legacy reviewer bootstrap with a literal password and global runtime/profile mutation paths.

Later [isolated StoreKit client implementation](release/apple-sandbox-client-2026-11-07.md) now
provides a separate six-module, zero-package build-only project. Three sealed arm64 builds pass
(simulator Debug, device Debug/Release), built plists are closed and linkage contains no Firebase.
Local one-shot and protected receipt adapters are implemented, not functionally accepted. No app
launch, install, purchase, activation or deployment; separately authorized state/storage tests remain open.

Latest [local state/storage follow-up](release/apple-sandbox-client-local-tests-2026-11-07.md):
86 explicitly authorized synthetic cases pass, including temporary SSD file IO; eleven modules
separate the actual device adapters from tested policy/orchestration. Three renewed sealed builds
pass with zero compiler errors/warnings. Real Keychain, iOS file protection, crash recovery and
Apple signatures/provider calls are not accepted by these tests. No app launch, install or purchase.

Latest [owned sandbox account and signing preparation](release/apple-sandbox-account-signing-2026-11-07.md):
one own DEU sandbox buyer created and read back; new password only in local Mac Keychain.
Existing developer identity, explicit profile, team and Nash device match locally. Minimal external
configuration read by Xcode, signing and purchase gates remain disabled; no signed client or install.
Updated license banner observed: Account Holder review and actual signature/provider acceptance remain open.

Latest [development-signed sealed client](release/apple-sandbox-client-signed-sealed-2026-11-07.md):
signed arm64 Debug build passes strict/deep verification and pinned Apple development leaf checks;
three binaries, embedded profile and four claimed entitlements match. Existing Xcode-managed
profile selected locally without provisioning updates. Compiled purchase getter is constant false,
run/expiry empty, buyer confirmation NO. No install/start/purchase or provider/device acceptance.

Latest [Nash device/data-retention preparation](release/apple-sandbox-device-preparation-2026-11-07.md):
targeted live metadata shows **1.0.6 / 10058** installed, inaccessible app container. Signed test
client collides on the same bundle ID. macOS blocks local backup enumeration; backup existence,
date and encryption are unknown, not absent. Read-only preflight and unapproved template prepared.
Encrypted backup evidence, capacity/password/coverage and credible app return path are still required;
no replacement, backup operation, install or launch authorized/executed.

Latest [backup/normal-app resolution](release/apple-sandbox-backup-resolution-2026-11-07.md):
public DE/US availability plus Connect deliverable version confirm 1.0.6 / 10058; no publication.
Owner connected Nash by USB; Finder shows zero local backups and encryption unchecked. Separately
approved empty encrypted Yotta storage created, opened, checked and detached. No MobileSync
binding, Finder encryption change, iPhone backup, installation or launch. Phone then disconnected;
data-preservation gate remains open despite the confirmed normal-app download path.

The [compatible rollout plan](release/compatible-server-rollout-runbook-2026-11-06.md) now names
ten functions in four stages. The [provider acceptance pack](release/payment-provider-acceptance-2026-11-06.md)
defines 37 cases, **none executed against a real provider**. Offline preparation validation is not
GO: isolated testing, actual Stripe API/item periods, Apple current-status policy, legacy compatibility,
runtime/configuration and acceptance signoff remain open. No cloud or Store change is authorized by this plan.

The new local WIP is not release-approved: the last authenticated live inventory lacks the native
subscription-admission and V2 checkout/recovery endpoints. The original 72 Detekt findings
and nine Lint warnings have since been [locally addressed](release/local-hygiene-lint-2026-11-06.md).
Local passes do not close cloud/version/acceptance gates. Build 10060 artifacts remain unchanged;
no new signed candidate, deployment or push.
[Current evidence and release sequence](release/release-readiness-2026-11-06.md).
[Local endpoint contracts, tests and coupled rollout gates](release/commerce-endpoint-preparation-2026-11-06.md)
are prepared, not deployed. The explicit gate timeout does not raise the operator budget or certify costs.
The dated store/archive snapshots below are historical and do not certify this WIP.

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
