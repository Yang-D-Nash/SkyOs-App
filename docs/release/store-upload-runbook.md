# 22kydwn Store Upload Runbook

Last updated: 2026-11-07 Europe/Berlin (local Apple authentication follow-up; no new store read/write or publication).
The [three-endpoint preparation](commerce-endpoint-preparation-2026-11-06.md) now has local/emulator
evidence; no server was deployed and no newer Store status was read. Existing historical upload
statements below are not reverified publication claims.
Owner: Release Engineering

Local server/payment follow-up, 06.11.2026: [reconciliation corrections and bounded evidence](payment-compatibility-2026-11-06.md).
No new console read, deployment, signing, upload, installation or publication in that pass.
Build-10060-originals remain unchanged; this is not a change to the live Store status.

Latest local successor: [Stripe period payload compatibility](stripe-period-adapter-2026-11-06.md).
77 focused Stripe cases within 232 local payment cases pass, alongside 100 source guards and
133 parsed modules. No actual Stripe setting, provider delivery, cloud runtime or Store status was verified.

Earlier local successor: [Apple current status, expiry and revocation](apple-current-status-2026-11-06.md).
81 Apple cases within 301 payment cases, 101 source guards and 137 parsed modules pass.
Latest [authenticated-source successor, 2026-11-07](apple-status-auth-source-2026-11-07.md):
reader bound in code; 53 auth cases within 122 Apple/342 payment cases, 101 guards and 139 modules pass.
Actual credential/revision/rights/provider acceptance is still missing. **Do not deploy or
auto-create/enable the new secret before approval.** No new real Apple/Store call or closed-app
revocation worker. Store publication state and original build 10060 remain untouched.

Fresh [Apple credential/rights preflight, 2026-11-07](apple-provider-preflight-2026-11-07.md):
correct signed-in app and Account Holder label observed; IAP keys `Active (0)`, required server
secret HTTP 404 and not bound to deployed iOS sync. Live runtime metadata is Node 22 with
max instances 20 versus local target 3; broad Editor binding reviewed but not changed.
No genuine status requests/purchases or Store mutations. Provider acceptance stays blocked.

Next operational plan: [ten-target, four-stage server rollout](compatible-server-rollout-runbook-2026-11-06.md)
and [37 provider acceptance cases](payment-provider-acceptance-2026-11-06.md), all still not run.
Thirteen approval/evidence gates remain unresolved. No deployment, provider purchase, secret/price change
or signing/upload is performed by the offline preparation tool. Actual Stripe period/API compatibility,
Apple current-status policy and isolated testing must be resolved before the affected payment paths are approved.

Single source of truth for current release state: this file.
If any other release note conflicts with this runbook, follow this runbook.

## Build Identity

### iOS
- Bundle ID: `com.skydown.ios`
- Display Name: `22kydwn` (from `SkydownApp-Info.plist`)
- Version: `1.0.8` (Applebinary uploaded; distribution-version draft not inspected)
- Build: `10060` (upload succeeded 05.11.2026; uploader reports processing, no review/publication)
- Team ID: `F3BNLG6L7P`

### Android
- Application ID: `com.nash.skyos`
- App Label: `22kydwn`
- versionName: `1.0.8` (local candidate)
- versionCode: `10060` (Play availability not yet checked; not uploaded)
- Play Billing Library: `8.3.0`

## Current Release Status

### 2026-11-06: new local WIP is not yet release-approved

Follow-up: [72 Detekt findings and nine Lint warnings locally addressed](local-hygiene-lint-2026-11-06.md).
This supersedes only the hygiene findings below, not the missing-backend or signed-release gates.

Read-only Firebase inventory confirms 76 functions but no `aiSubscriptionPurchaseGate`,
`startMerchCheckoutV2` or `recoverMerchCheckoutRequest`, which current native source needs.
Broader local Android quality gate failed with 72 Detekt findings. Earlier debug/test/source
passes are not a full release pass. New net-revenue owner transport remains disabled.
No deployment, installation, push, store read/write or new artifact upload in this audit;
existing 10060 IPA/AAB hashes unchanged. [Evidence and blockers](release-readiness-2026-11-06.md).

### 2026-11-05: approved Google Alpha10060 published to selected testers

Owner requested publication and renewed the request after pending review. Fresh console
readback showed exactly one approved publishable change, closed Alpha10060 (1.0.8),
no remaining review item. Published that single change and confirmed the irreversible
publication dialog. Overview now says last published November5 with no pending publishable
changes. Alpha track readback: active latest10060 (1.0.8), **Für ausgewählte Tester verfügbar**,
published November5. Not Android production; no production promotion, tester/group/country
changes or GitHub Actions. Managed publishing remains enabled.

Apple session expired on refresh (login page). No current Apple review result confirmed
and no Apple release action taken. Requires owner login before inspecting/releasing 10060.

### 2026-11-05: Google closed-test 10060 submitted for review

Owner explicitly authorized review submission of Alpha 1.0.8/10060, no public release.
Verified exact app/track/build and unchanged 100% closed-track rollout scope; saved release
preview into publishing overview. Overview contained exactly one unsent change, Alpha
10060 (1.0.8); managed publishing was already enabled and left unchanged. Clicked the
single-change review action and confirmed its dialog. No unrelated changes batched.

Readback: **Änderungen, die überprüft werden**, Alpha10060; automatic prechecks running,
UI says submission proceeds after those checks (up to14minutes displayed). This is acceptance
of the send request, not proof prechecks passed, human review started or approval. Managed
publishing remains enabled, no publication/production/tester/key/Actions changes performed.
Existing ready-to-publish items remained collapsed and were not published or modified.

### 2026-11-05: native-symbol warning investigated, remains advisory

All eight native SOs in 10060 are pre-stripped AndroidX libraries with no `.symtab`/`.debug_*`;
matching merged inputs are byte-identical to uploaded AAB. No genuine matching debug package
available locally. Added FULL symbol collection for future releases; Gradle task configuration
passed, no NDK installed or new10060 artifact uploaded. Rechecked Play preview: still exactly
one missing-native-symbols warning, no displayed blocking error. No rollout/submission.
[Evidence and limits](native-symbol-warning-10060.md). Later preview lists two release-note
languages; earlier one-language readback was a transient observation, not proof English was lost.

### 2026-11-05: Google Play Alpha 10060 uploaded and saved as draft

Downloaded the public upload certificate from the signed-in app's signing management,
not the distinct Google app-signing certificate. SHA-256 exactly matches the signed AAB:
`30:97:60:91:6B:65:9D:AC:44:0F:D4:33:56:04:88:57:1E:F4:21:BE:33:E9:D5:F1:AD:0B:78:2C:14:63:99:46`.
No key/reset/signing setting changed. Uploaded exact AAB hash documented in candidate report.

No existing release draft was found in Alpha or internal testing. Created a new draft in
the existing closed Alpha track (4698845272042113285), release 5. Saved 10060 (1.0.8),
target SDK37/min26. Preview shows one warning, missing native debug symbols; no blocking
error displayed. No loss of supported devices reported. Did not click final preview Save,
send changes for review or start rollout. Track readback confirms **10060 (1.0.8) Entwurf**;
old 10058 (1.0.6) remains available to selected testers. Tester/group/country settings unchanged.
Only German notes persisted after reload; do not claim English notes or a new locale saved.
Dashboard directly shows 3 of 12 required opted-in testers; production remains inactive.

### 2026-11-05: 1.0.8/build 10060 submitted for review

Owner explicitly authorized review submission. Rechecked version 1.0.8/build 10060 and
MANUAL release, clicked Add for Review, verified the single draft item 1.0.8 (10060),
then Submit for Review. Console confirms **Waiting for Review**, **1 Item Submitted**,
**Draft Submissions (0)** and MANUAL release still selected. No public release performed;
public 1.0.6 remains Ready for Distribution. Google Play, backend and GitHub unchanged.

### 2026-11-05: 1.0.7 replaced by prepared 1.0.8/10060 draft

Owner confirmed personal agreement acceptance and explicitly authorized replacing the
pending 1.0.7 release. Cancel Release confirmed; 1.0.7 temporarily became Developer Rejected.
Detached old 10059 build, changed editable version to 1.0.8 and assigned processed build
10060. Updated German What's New and replaced stale review notes referencing 1.0.4/1.0.5
and automatic release. Existing review credentials/contact and other product metadata kept.

Saved and reloaded console readback: **1.0.8 Prepare for Submission**, build **10060**,
**MANUAL** release selected, Save disabled, Add for Review enabled, no visible alerts.
Review credentials/contact fields present (contents not logged, authentication not tested).
Public 1.0.6 remains Ready for Distribution. No Add for Review click, review submission,
public release, installation, backend deployment or GitHub Actions. Local documentation
and release changes remain uncommitted; do not imply GitHub is updated for this step.

### 2026-11-05: processing confirmed in signed-in console

TestFlight iOS directly shows 1.0.8/build 10060 **Ready to Submit**, internal group Main.
App overview shows older 1.0.7 **Pending Developer Release** and an updated Developer Program
License Agreement notice. Owner must personally review/accept the current agreement.
No distribution assignment, review, withdrawal or release action performed in this check.

### 2026-11-05: Apple upload succeeded; existing Android upload key recovered

Owner separately authorized Applebinary upload and finding the existing Android upload key.
`ios-upload.log` confirms `Uploaded Skydown App` / `EXPORT SUCCEEDED`, package processing,
for 1.0.8/10060. No distribution draft modified, review submitted/withdrawn or public release.
App Store Connect processing/selectability has not been independently verified in console.

Existing Android upload key and properties recovered from a prior local build cache, copied
with restricted permissions outside Git to `/Volumes/SkyOS-Workspace/Signing/Android/`.
Certificate fingerprint matches that cache's old signed AAB; console upload-certificate
matching is still required before Play upload. No new key, password disclosure or debug signing.
First signed Release attempt exposed an R8-generated non-local-return marker in the external
video player. Equivalent if/else branch replaces the inline-block early return; optimized,
signed release retried successfully: AAB/APK 1.0.8/10060 and R8mapping copied to
`/Volumes/SkyOS-Workspace/IDE/Release-1.0.8-10060/android/`. Version/APK signature verified;
AAB jarsigner verification succeeds with documented certificate/ZIP-stream warnings.
No Playupload or Playvalidation claimed. Follow [candidate evidence](update-1.0.8-10060.md).

### 2026-11-05: new local candidate, no store changes

Source checkpoint `78b2a292` is synchronized on GitHub main, committed with `[skip ci]`.
New local version metadata is 1.0.8/10060 on both platforms, following the recorded
1.0.7/10059 Apple submission. Current console/review state and number availability have
not been reverified; historical November 1 status below is not a current live readback.
No review withdrawn, submitted or publicly released. No upload, installation, backend
deployment, new certificate or paid Actions run. Candidate evidence and blockers:
[update-1.0.8-10060.md](update-1.0.8-10060.md).

iOS local archive and App Store Connect export succeeded. Verified distribution IPA:
`/Volumes/SkyOS-Workspace/IDE/Release-1.0.8-10060/export/22kydwn.ipa`.
Version/build 1.0.8/10060, com.skydown.ios, team F3BNLG6L7P; deep/strict signature,
production APNs, Apple Sign-In and non-debug entitlements verified. Not uploaded.
Android release compilation succeeds, but signed AAB/APK creation is blocked by missing
existing upload-keystore configuration. No debug-signing fallback or replacement key.
Identity/static checks pass; native/provider acceptance and deployment compatibility remain open.

### 2026-11-01: submitted to Apple review

- Following the owner's continuation request, rechecked 1.0.7/build 10059 and `MANUAL`
  release, added that version for review, then submitted the single-item draft submission.
- Signed-in readback confirms **1.0.7 Waiting for Review**, build **10059**, `1 Item Submitted`
  and `Draft Submissions (0)`. Manual release remains checked; public 1.0.6 was not replaced
  by a release action. No installation or cloud deployment performed.
- Earlier entries below describe preparation milestones; their pending-review wording is
  superseded by this confirmed submission. Approval/rejection and public release remain pending.

### 2026-11-01: processed build selected and saved

- TestFlight build 10059/version 1.0.7 reached `Ready to Submit`. Selected that exact build
  in the prepared iOS 1.0.7 distribution draft and saved successfully.
- Fresh page reload confirms build 10059/version 1.0.7, persisted German update notes,
  `MANUAL` release and disabled Save button (no outstanding edits).
- Distribution version remains `Prepare for Submission`. `Add for Review` was not clicked;
  no review submission, public release, installation or cloud deployment performed.
- The earlier Xcode authentication blocker and processing wait below are resolved.
  Vendor dSYM warnings remain as recorded. Native functional acceptance is not inferred from
  successful upload/assignment; review submission remains the next separate decision.

### 2026-11-01: upload succeeded after renewed Xcode authentication

- Owner renewed Xcode Apple-account authentication. The existing verified archive upload
  completed successfully: `Uploaded Skydown App` / `EXPORT SUCCEEDED`.
- Signed-in TestFlight readback confirms version 1.0.7/build 10059 in `Processing`, created
  01.11.2026 at 22:40 Europe/Berlin. This resolves the earlier Xcode account-access blocker.
- Evidence: `upload-auth-renewed.log` in the release directory below. Five vendor-framework
  dSYM warnings remain (FirebaseFirestoreInternal, absl, grpc, grpcpp, openssl_grpc); binary
  upload succeeded. These reduce crash-symbolication coverage, not the meaning of upload success.
- Build assignment to the saved 1.0.7 draft awaits Apple processing. Manual release remains
  intended; no review submission, public release, installation or cloud deployment performed.

### 2026-11-01: confirmed Git snapshot, signed artifact and Apple draft

- App source snapshot `9569e7cf3c6b412adb9bb221d4679ee35b346c7a` is on GitHub `main`.
  Local/remote SHAs matched after fetch; zero Actions runs observed for this explicitly
  CI-skipped snapshot. Remote CI is unverified, not green. Documentation follow-up commits
  do not change the app binary's source snapshot.
- Fresh static hygiene and release-identity checks passed; 23 new source/test files scanned
  for targeted credential/artifact markers without findings. One extra EOF blank line removed.
  This is not a full secrets/history/security audit. No source dependency upgrade or live write.
- Created App Store Connect iOS 1.0.7 draft (`Prepare for Submission`), saved German update notes
  and confirmed `MANUAL` release. Only German was localized; no new locales added, other product
  metadata and existing 1.0.6 distribution untouched. `Add for Review` was not clicked.
- Release archive compilation succeeded with locked existing package versions on the SSD.
  Global manual signing was rejected for package resources; the Xcode-managed profile also
  rejected manual signing. Temporary app-target signing settings were restored exactly.
- The unsigned-archive export initially lacked requested app entitlements. That artifact was
  rejected and retained under `rejected-export-missing-capabilities`, never uploaded. The
  generated archive app/frameworks were signed with the existing Apple Distribution identity
  and store profile; archive signing metadata was updated to the actual verified identity.
  Automatic distribution export then succeeded with the expected capabilities intact.
- Final IPA: `/Volumes/SkyOS-Workspace/IDE/Release-1.0.7-10059-ZU8xWzFQ/validated-export-final/22kydwn.ipa`.
  SHA-256: `0cf696a0dfe5ffc46addd97dd3afdf741016ce84674f985e89ba247a7781ed0a`.
  Identity: `com.skydown.ios`, 1.0.7 (10059), team F3BNLG6L7P, Apple Distribution.
  Deep/strict signature verification passed. Confirmed production APNs, Apple Sign-In Default,
  matching application/keychain group and `get-task-allow=false`. No replacement key/certificate.
- Archive: `.../Release-1.0.7-10059-ZU8xWzFQ/Skydown-App-1.0.7-10059-export-sign.xcarchive`.
  Evidence in the same release directory: `archive-export-sign.log`, `export-final.log`,
  `upload.log`, export options and rejected intermediate logs. Do not upload rejected exports.
- **Upload did not succeed.** Xcode reports `Failed to Use Accounts`: App Store Connect access
  for F3BNLG6L7P is required in Xcode Accounts. Browser authentication is present but does not
  authenticate this Xcode uploader. Owner asked to renew that account login; no passwords/codes
  requested in chat. Retry the existing archive upload only after account access is restored.
- No TestFlight processing of 10059, build assignment, review submission, public release,
  iPhone installation, Firebase deployment or Google Play upload claimed by this checkpoint.

Resume command (does not submit review or publish):

```bash
xcodebuild -exportArchive \
  -archivePath /Volumes/SkyOS-Workspace/IDE/Release-1.0.7-10059-ZU8xWzFQ/Skydown-App-1.0.7-10059-export-sign.xcarchive \
  -exportPath /Volumes/SkyOS-Workspace/IDE/Release-1.0.7-10059-ZU8xWzFQ/upload-export \
  -exportOptionsPlist /Volumes/SkyOS-Workspace/IDE/Release-1.0.7-10059-ZU8xWzFQ/ExportOptions.plist
```

After success, wait for Apple's processing, verify 10059/version/entitlements and select the
build in the saved 1.0.7 draft. Keep manual release; review submission is a separate decision.

### Earlier preparation entry (2026-11-01; outcomes superseded above)

- Owner requested hygiene, GitHub synchronization and Apple update preparation. One-time
  `[skip ci]` push explicitly approved; no paid GitHub options or remote CI run authorized.
- Local iOS/Android Debug compilation, Android Detekt and full static guards passed for the
  latest source; targeted artist-creation policy checks passed (eight Swift assertions and one
  Android JUnit method containing eight assertions). These do not replace native acceptance.
- Signed-in App Store Connect readback: iOS 1.0.6 `Ready for Distribution`, latest TestFlight
  build 10058; version 1.0.7/build 10059 was not listed. Other apps were not changed.
- Apple initially displayed a new Developer Program License Agreement. The owner subsequently
  confirmed personal acceptance; no agreement was accepted by the agent.
- Preparing the existing source identity 1.0.7/10059 with existing Apple Distribution identity
  and matching store profile, without creating replacement certificates or changing cloud data.
  Archive/upload outcomes remain pending until explicitly recorded below. No installation,
  review withdrawal, review submission or public release performed by this preparation entry.

### 2026-10-30: 1.0.7 source candidate, not yet releasable

Release preparation evidence: VERSION, Android versionName/versionCode and all Xcode target/configuration versions updated together to 1.0.7/10059. `scripts/release_identity_check.sh` passed for both identities/Firebase mappings. Android `assembleRelease bundleRelease` correctly failed before producing new release artifacts because upload signing is not configured in this checkout. No debug-signing bypass, no outputs deleted, no replacement key created. iOS unsigned Release compilation started; result below when available. Apple Distribution certificate exists locally, but that alone is no signed archive/export evidence. No fresh store version availability check or upload. Operator must supply/restore existing Play upload-key configuration, not invent a replacement key.

Native Messenger-/Support-/Ownerchat modules are prepared on both platforms. The owner handles device acceptance; this is not an automatic visual-parity proof for subsequently added code. Realtime chat Rules and directChatRealtimeEnabled are live. The targeted notification/order/briefing server rollout and narrow owner-read Rules extension have since been completed, including both notification gates and bounded dispatch capacity. See [actual rollout evidence](../handbooks-and-rollout-2026-10-30.md). Native onboarding and notification UI still require the separately authorized app update; no upload or public release is implied. AI text transport was deployed separately and the operator confirmed a working reply; image/agent migration is not implied. Local version selection is not proof of available store version/build numbers. Existing 1.0.6 history below remains historical. Pending source/cost/version files are now consolidated for an archival checkpoint before local cache cleanup, not a new deployment.

### 2026-10-23 candidate preparation and direct console check

- Candidate 1.0.6 (10057) on both platforms; see [update-1.0.6-10057.md](update-1.0.6-10057.md) for scope and evidence.
- Apple console directly read: 1.0.5 (10056), Ready for Distribution. Historical Waiting for Review entries below are superseded.
- Google dashboard directly read: production inactive; closed test has 1 of 12 required opted-in testers; 14-day prerequisite not satisfied. Existing closed track: Alpha. Pending changes not submitted for review.
- No automatic public release, no tester/account/legal-data changes, no shop opening or cloud deployment authorized by this preparation.
- Android 1.0.6 (10057): signed AAB built/verified and accepted in Alpha release preview. Saved in Publishing overview, not submitted for review. Pending unrelated tester email-list removal must be resolved with the owner before batch submission.
- iOS 1.0.6 (10057): corrected archive identity verified; upload succeeded (`Uploaded Skydown App`, `EXPORT SUCCEEDED`). Third-party dSYM warnings remain. Processing/build attachment and review are separate, not confirmed by upload. Hardcoded old Info.plist build value fixed to use the project setting.
- Subsequent Apple console confirmation, 2026-10-23: 1.0.6 created, build 10057 attached, German release notes saved, manual release selected. Explicit owner approval to proceed on Apple received; submitted successfully and console shows `Waiting for Review`, `1 Item Submitted`. No automatic/public release. Google remains saved but not submitted because of the unrelated pending tester-list removal.

### 2026-10-18 complete related-video selection

- Source `459c04d3` includes selection of every related clip, full-video-first ordering,
  literal artist-credit fallback and the 16 verified Firebase metadata corrections.
- New candidate: `1.0.5 (10056)`. Archive/signature verification passed; upload succeeded
  at 22:19 CEST on 2026-10-18 (`EXPORT SUCCEEDED`). Apple processed the build to Ready to Submit.
- Archive: `/Users/yangd.nashblank/.cache/skyos-release-10056/Skydown-App-1.0.5-10056.xcarchive`.
- Known five Firebase/gRPC vendor-framework dSYM warnings remain; binary upload succeeded.
- Build `10055` was removed from review and replaced with `10056` on 2026-10-18.
- Final signed-in readback confirms iOS `1.0.5` **Waiting for Review**, selected build **10056**,
  and **MANUAL** release. No public rollout was performed.
- Functional tests remain owner-operated; this task performs compilation, signing and release checks.

### 2026-10-18 music and video update preparation

- Source includes music hub tracks and song-to-video navigation from commit `12c167d3`.
- iOS `1.0.5 (10055)` archived successfully; archive app identity and signature verified.
- App Store Connect upload succeeded on 2026-10-18 at 10:49 CEST (`EXPORT SUCCEEDED`).
- Archive: `/Users/yangd.nashblank/.cache/skyos-release-10055/Skydown-App-1.0.5-10055.xcarchive`.
- Apple processed build `10055` to Ready to Submit. Five missing vendor-framework dSYM warnings remain
  (FirebaseFirestoreInternal, absl, grpc, grpcpp, openssl_grpc); binary upload succeeded.
- Build `10054` was removed from review and replaced with `10055` on 2026-10-18.
- Submitted `1.0.5 (10055)` at 10:53 CEST; signed-in App Store Connect readback confirms
  **Waiting for Review**, build **10055**, and one item submitted. Manual release remains selected.
- Functional/device tests remain delegated to the owner. No Firebase data migration was performed.

### 2026-10-17 media-coordination update

- `main` at `e8529163` is pushed to GitHub and is the source of the current iOS candidate.
- iOS `1.0.5 (10054)` archived successfully for App Store distribution with the Apple Distribution
  certificate for team `F3BNLG6L7P`.
- The App Store Connect upload completed successfully at 18:10 CEST. Apple processed build `10054`
  to Ready to Submit in TestFlight.
- The only upload diagnostics are missing dSYMs for prebuilt FirebaseFirestoreInternal, absl, gRPC,
  grpcpp and openssl_grpc frameworks. The IPA upload itself succeeded.
- The previous 1.0.5 submission using build `10053` was removed from review. Build `10054` was
  selected as the only version build and submitted at 18:29 CEST; App Store Connect reports
  **Waiting for Review**. Manual release remains selected, so approval does not publish it.

### 2026-10-16 update preparation

- Existing listing, not a new app: public Apple lookup reports **Skydown x 22 1.0.4**, bundle
  `com.skydown.ios`. Source is **1.0.5 (10053)**; App Store Connect build availability is not yet checked.
- Modernization checkpoint `a1386c0fa3b301e5812c90f257298b0d2511ca96` is on GitHub `main`.
  Local static guards passed. CI/tests were explicitly skipped; no fresh functional acceptance implied.
- **2026-10-16: Release build and archive 1.0.5 (10053) succeeded; Xcode binary upload completed
  with `Uploaded Skydown App / EXPORT SUCCEEDED`.** Signed-in TestFlight readback subsequently
  confirms 1.0.5 (10053) **Ready to Submit**. App Store distribution-version selection is still open.
  Three missing gRPC-family dSYM warnings remain; review details in the preparation handoff.
  No review submission or public rollout was performed. Public version remains 1.0.4 as last observed.
- **Owner action required:** App Store Connect requests Account Holder/Legal acceptance of the
  updated Paid Applications Schedule (and current Developer Program License Agreement if needed).
  No agreement was accepted, no new distribution version saved and no submission performed.
- **Subsequent resolution on 2026-10-16:** owner reported accepting the agreements; Business readback
  confirmed Free/Paid Apps agreements Active. Created/saved 1.0.5 distribution draft with build 10053,
  German update notes and a closed-shop clarification appended to existing review notes. Manual
  release selected; no automatic publication. Status Prepare for Submission; Add for Review not clicked.
- Shop config was read-only verified as `isOpen: false`. Owner intentionally defers selling and
  invoice automation. Customers can browse the collection; source checkout UI is paused for normal
  customers. This is source/config inspection, not a complete on-device purchase-block verification.
- Invoice/outbox modules are unfinished backend drafts, not deployed. Do not include them in a broad
  Functions rollout or promise automatic invoice delivery in review notes/release copy.
- Current native AI text source uses server streaming. The old Spark/direct-client architecture below
  is historical, not the update's routing contract. Blaze is owner-reported enabled. Endpoint/config
  compatibility, account authorization, consent and budget behavior require current release acceptance.
- The owner subsequently requested continuation using the signed-in Apple account: a binary upload
  via Xcode is authorized after archive validation. This does not authorize cloud deployment, shop
  opening, review submission or public release. Fresh Release compilation and identity evidence are recorded
  in `docs/release/ios-update-preparation-2026-10-16.md` when available.

### Historical observations (through August; revalidate rather than assume current)

- Live Apple storefront: **Skydown x 22 1.0.4**, publicly reported by Apple since 2026-08-08. The accepted submission history associates it with build `10052`; the installed app uses **22kydwn** as its platform and launcher identity.
- Current source candidate: iOS **1.0.5 (10053)** and Android **1.0.5 (10046)**. It improves YouTube URL normalization, card/thumbnail presentation and playback/browser fallbacks, and refines the complete owner/admin create/edit/publish/hide/feature/delete flow. It is **not archived, uploaded, submitted or public** yet.
- Spark AI architecture: Bot text uses Firebase AI Logic with the Gemini Developer API and `gemini-3.5-flash-lite`; it no longer depends on the `generateAiText` Cloud Function. Visuals and Agent retain their server callables and show a clear paid-server-plan notice when those endpoints are unavailable.
- Firebase AI Logic is connected through the Gemini Developer API for project `skydown-a6add`; retain a production-candidate text prompt smoke before final review submission.
- Android source identity is **22kydwn 1.0.5 (10046)** with the same product changes. A Play upload requires the local service-account credential path and an explicit release decision. No public Play availability is claimed.
- Build `10048` fixes the stale iOS catalog state that could send the Dangu link to JANNO and adds a Dangu route regression test.
- The targeted Dangu iPhone UI regression passed on an iPhone 17 Pro / iOS 26.5 simulator on 2026-07-19: Dangu opened the Dangu Artist Page and no JANNO navigation was present.
- The same targeted Dangu regression passed on the paired iPhone 16 Pro on 2026-07-29: 1 UI test, 0 failures; Dangu opened the Dangu Artist Page and JANNO navigation was absent.
- Artist matching and canonical mappings are aligned across iOS, Android and shared logic; MAVE040 uses the corrected Spotify Artist ID.
- Gewerblicher Anbieter is consistently identified as **Nguyen Phuong Ngoc Anh (Yang D. Nash - Skydown)** with the current Hamburg address, support email and phone `+49 173 1545312`.
- Backend dependency hardening moved Nodemailer and the affected network/protobuf packages to patched versions. The production audit now reports zero critical findings; four high findings remain transitive in the current Genkit/OpenTelemetry tree and require an upstream-compatible migration rather than an unsafe forced downgrade.
- App Review follow-up from 2026-06-16 is handled by build `10047`: Sign in with Apple from the login screen now shows the required pre-auth Terms/Privacy consent plus optional AI data-sharing disclosure before provider auth, no longer rejects fresh Apple IDs that create an account from the login flow, and can bootstrap/repair the signed-in user profile after provider auth.
- Production `system/runtimeConfig` was checked at 2026-06-16 16:08 CEST for App Review: `registrationsEnabled=true`, `lockdown=false`, `userWritesEnabled=true`, `uploadsEnabled=true`, so fresh Apple reviewer accounts can be created during review.
- App Review follow-up from 2026-06-15 is retained in build `10047`: default launch opens the interactive landing immediately and no longer waits on the intro video / AVPlayer completion path.
- App Review follow-up from 2026-06-13 is retained in build `10047`: AI access requires explicit in-app data-sharing consent before personal data can be sent to the third-party AI service.
- Remote config blocker found on 2026-06-07: production `appConfig/paymentMethods.aiSubscriptions` is empty, so StoreKit products will not load until the remote config is enabled with the iOS Product IDs and Apple App ID.
- `./scripts/release_identity_check.sh` must pass against the build identity block above before archive/upload.
- Store copy source: `docs/store-listing.md` (App Store + Play descriptions and keywords).
- App Store Connect accepted the final 1.0.4 submission without a trader-status or contact-data blocker; Apple later published version 1.0.4 on 2026-08-08.
- Android hotfix candidate: versionCode `10034` corrects the German Payments provider copy (`Stripe`, not `Streifen`) and German close labels. It was uploaded to Google Play internal testing as a draft at 2026-05-12 14:28 CEST, later completed on the internal track, and is not production/public.
- Google Play API status at 2026-05-12 15:15 CEST: internal track contains `10034` with status `completed`; production, beta, and alpha tracks have no releases. The Samsung Fold installed Play package `versionCode=10034` at 2026-05-12 17:03 CEST and passed the Play-installed hotfix smoke.
- Previous store uploads iOS `10029` and Android `10032` are superseded and must not be selected for tester/public rollout.
- Post-release mode is active: monitor crashes, first-session analytics, purchase/restore behavior, auth, AI, Music, Video, Shop, Orders, Settings, push permission, calculator lead/support requests, and reminders from installed store builds.

## Fastlane: store upload lanes

Definitions live in `fastlane/Fastfile`. Common prerequisite: repo root shell, **`fastlane`** on `PATH`, and a **fresh release AAB** at `androidApp/build/outputs/bundle/release/androidApp-release.aab` (after `./scripts/android_release_clean_build.sh` or equivalent). Every Android lane runs `scripts/verify_android_release_artifacts.sh` before talking to Play.

Discover lanes anytime:

```bash
cd "$REPO_ROOT" && fastlane lanes
```

### Google Play — internal testing (`internal` track, draft release)

Uses `SUPPLY_JSON_KEY` pointing at your Play Console **service-account JSON file** path (never commit that file).

```bash
export SUPPLY_JSON_KEY="/secure/path/play-service-account.json"
cd "$REPO_ROOT"

fastlane android validate_android_internal   # validates only — no upload
fastlane android upload_android_internal      # uploads AAB as draft to internal testing
```

### Google Play — production track (soft / public rollout)

Production lanes default to **`ANDROID_PLAY_TRACK=production`** and **`ANDROID_PLAY_RELEASE_STATUS=draft`** so the binary lands as a **Play Console draft** on the production track; you promote and publish from the console unless you deliberately override.

```bash
export SUPPLY_JSON_KEY="/secure/path/play-service-account.json"
cd "$REPO_ROOT"

fastlane android validate_android_production
fastlane android upload_android_production
```

Optional overrides (see `Fastfile` for behavior):

| Variable | Role |
|---------|------|
| `ANDROID_PLAY_TRACK` | Default `production`; set only if you use a named custom track deliberately. |
| `ANDROID_PLAY_RELEASE_STATUS` | Default `draft`; set to `completed` or `inProgress` only when you intend an automated rollout state (know what you are doing in Play Console). |
| `ANDROID_PLAY_ROLLOUT` | Phased rollout fraction (example `0.12` for **12%)** — only honoured when status is **`completed`** or **`inProgress`**. |

Still skips metadata/screenshots/changelogs in Fastlane (`skip_upload_*` flags); listings remain edited in Play Console unless you extend the lane.

### App Store Connect — binary upload via Fastlane (optional)

Historical primary path remains **`xcodebuild -exportArchive` → `destination=upload`** using your `ExportOptions-*.plist` (see Upload Status notes below).

Optional Fastlane lane **`upload_ios_app_store_connect`** uploads an **existing IPA** without submitting for review and without altering metadata/screenshots in App Store Connect.

```bash
cd "$REPO_ROOT"

export IOS_IPA_PATH="build/ios/22kydwn.ipa"                # repo-relative or absolute
export ASC_KEY_ID="YOUR_KEY_ID"
export ASC_ISSUER_ID="YOUR_ISSUER_UUID"
export ASC_KEY_PATH="/secure/path/AuthKey_XXXXXXXXXX.p8"   # Download once from ASC → Users and Access → Keys

fastlane ios precheck_ios_ipa
fastlane ios precheck_ios_asc_credentials   # optional: env + .p8 path only
fastlane ios upload_ios_app_store_connect   # uploads IPA; finalize review/submit in App Store Connect UI
```

`Fastfile` uses bundle id `com.skydown.ios` for this lane. Keep API keys **out of git** like `SUPPLY_JSON_KEY`.

### Public legal / support URLs (reference)

Hosting serves `site/` at **`https://skydown-a6add.web.app`**. The refreshed home, privacy, terms,
support and imprint pages were deployed and returned HTTP 200 on 2026-07-19; `/imprint` exposes the
confirmed provider name, Hamburg address and support email.
The privacy page was redeployed and live-verified on 2026-08-03 after the AI change; it now distinguishes
Firebase AI Logic for client-side text from Vertex AI for server-side Visuals and Agent execution.

## Current RC Artifacts

- iOS `1.0.5 (10053)` / Android `1.0.5 (10046)`: source identity only. No signed iOS archive,
  IPA, Android release AAB/APK, store upload or public rollout exists for this candidate yet.
- iOS `1.0.4 (10052)`: fresh archive and Apple Distribution IPA built from Git commit `e522fea9997ce8107fb4c1c5990d81ceaac626a7` passed identity, certificate-chain, signature and production-entitlement validation on 2026-08-07. App Store Connect upload succeeded at 00:30 CEST. Archive: `/private/tmp/skyos-release-10052/build/ios/Skydown-App-1.0.4-10052.xcarchive`; IPA: `/private/tmp/skyos-release-10052/build/ios/export-10052/22kydwn.ipa`; IPA SHA-256: `f48f3799fa411457b749373a02a0e0e1b6ba1c1bc1c776579a54bb3b99c9b2e3`.
- iOS `1.0.3 (10051)`: fresh signed archive and Apple Distribution IPA passed identity/signature validation on 2026-08-05; App Store Connect upload succeeded at 20:06 CEST and the package entered processing. Archive: `/Users/yangd.nashblank/.cache/skyos-release-10051-v103/build/ios/Skydown-App-1.0.3-10051.xcarchive`; IPA: `/Users/yangd.nashblank/.cache/skyos-release-10051-v103/build/ios/export-10051/22kydwn.ipa`; IPA SHA-256: `2663043ae01396c183053790490f3931c824c41390c3183edad993315bbe7fb5`.
- iOS `1.0.2 (10050)`: signed archive and Apple Distribution IPA passed identity/signature validation on 2026-08-03; App Store Connect upload succeeded at 22:19 CEST, processing completed, and build `10050` was assigned to the saved `1.0.2` version at 22:43 CEST. Archive: `/Users/yangd.nashblank/.cache/skyos-release-10050/build/ios/Skydown-App-1.0.2-10050.xcarchive`; IPA: `/Users/yangd.nashblank/.cache/skyos-release-10050/build/ios/export-10050/22kydwn.ipa`; IPA SHA-256: `068ffc2a50ae132b76fc179099f8f6885dfbb500614f11ed3b8b64fc6092d589`.
- iOS `1.0.1 (10049)`: signed archive and Apple Distribution IPA passed identity and signature validation on 2026-08-03; App Store Connect upload succeeded at 21:33 CEST and the package entered processing. IPA SHA-256: `ff51cf1cc177ddefb2c49ea1d67bb93a6082aa3edceb62395fce719f529337d6`.
- Android `1.0.1 (10042)`: clean signed APK/AAB release gate passed on 2026-08-03. AAB SHA-256: `2c342f3c41ecca48882b5a906a071bbbf385cd90dd9f365fe06d828e0431baf8`.
- Previous iOS candidate `1.0.1 (10048)`: release simulator coverage passed on 2026-07-19; signed archive and identity/signature validation passed on 2026-07-29; the targeted Dangu UI regression passed on the paired iPhone 16 Pro; App Store Connect upload succeeded at 2026-07-29 23:11 CEST and Apple marked the build as verified.
- Previous Android source candidate `1.0.1 (10041)`: shared tests, debug Kotlin compilation, Android Lint and Detekt passed on 2026-07-19; it is superseded by `10042`.
- Do not reuse any `1.0.0` archive for the 1.0.1 App Store version.

## Historical Build Artifacts

- iOS archive: `build/ios/Skydown-App-1.0-10047.xcarchive` built successfully at 2026-06-16 15:52 CEST.
- iOS UI/unit evidence: `xcodebuild test -skip-testing:"Skydown AppUITests"` passed for build identity `10033` at 2026-05-17 14:37 CEST; the store core-navigation smoke also passed at 2026-05-17 14:51 CEST.
- iOS launch evidence: Release simulator build `10047` was clean-installed and launched on iPad Air 11-inch (M4), iPadOS 26.5 simulator; screenshot captured at `/private/tmp/skydown-auth-10047-launch.png` shows the interactive landing after 4 seconds.
- iOS upload evidence: `xcodebuild -exportArchive` reported App Store Connect upload success for build `10047` at 2026-06-16 15:57 CEST.
- iOS review backend evidence: public Firestore read of `system/runtimeConfig` at 2026-06-16 16:08 CEST showed registrations and user writes enabled with lockdown disabled.
- iOS build `10047` belongs to the published 1.0 release history and is superseded for new submissions.
- Android AAB: `androidApp/build/outputs/bundle/release/androidApp-release.aab`, versionCode `10040`.
- Android APK: `androidApp/build/outputs/apk/release/androidApp-release.apk`, versionCode `10040`.

## Upload Status

### Current 1.0.5 Status

- iOS `1.0.5 (10053)` and Android `1.0.5 (10046)` are the current repository identities.
- Release identity, Android Debug compilation/unit tests, Functions syntax/39 Node tests, internal
  Markdown links and diff hygiene passed on 2026-08-10.
- The YouTube iOS code passed a generic device Debug build before the identity/docs-only bump. A
  fresh post-bump iOS verify run was stopped after prolonged external-USB I/O and must be repeated.
- Firestore/Storage rules are unchanged and previously passed. The 2026-08-10 repeat did not start
  because the cleaned Firestore emulator download did not complete; rerun it before archive/upload.
- iOS archive/export/signing, Android signed AAB/APK, store upload, review submission, device smoke
  and public rollout are **not performed** for 1.0.5.
- Do not reuse a 1.0.4 archive or describe the 1.0.5 YouTube UI changes as live.

### Public 1.0.4 Status

- Build `10052`: **ARCHIVED, EXPORTED, UPLOADED, SELECTED, AND SUBMITTED FOR APP REVIEW** on 2026-08-07. The archive was produced from clean pushed commit `e522fea9997ce8107fb4c1c5990d81ceaac626a7`; iOS tests passed 14/14, Android validation passed, production guards passed 3/3, Firebase emulator tests passed 51/51, and Firestore rules were deployed successfully.
- App Store Connect upload: **SUCCEEDED** at 00:30 CEST; Apple reported `Upload succeeded` and processed build `10052` to `Ready to Submit`. The non-fatal missing vendor-dSYM warnings affect precompiled FirebaseFirestoreInternal/absl/gRPC frameworks only; the app package and app dSYM upload succeeded.
- App Store version `1.0.4`: **CREATED, SAVED, AND MAPPED TO BUILD 10052** with the corrected German release notes, complete App Review notes, inherited screenshots and automatic release after approval.
- App Review submission was accepted after entering **Waiting for Review** at 00:36 CEST on 2026-08-07. Submission ID: `ae1023e5-5a07-4be1-9587-8ed695da35f2`; no metadata, trader-status or compliance blocker was reported at submission.
- Public rollout: **LIVE**. Apple's public lookup record reports version `1.0.4` with current-version release timestamp `2026-08-08T00:10:44Z`.

### Previous 1.0.3 Status

- Build `10051` source correction: **ARCHIVED, EXPORTED, UPLOADED, AND SELECTED FOR VERSION 1.0.3** on 2026-08-05; the full Artist catalog remains available and `Dangu61` canonicalizes to the single visible `Dangu` entry. Release identity, static catalog guards, iOS unit suite (12/12), Android catalog unit test, and Debug Kotlin compilation passed. The fresh `1.0.3 (10051)` archive and Apple Distribution IPA passed identity/signature validation, App Store Connect accepted the upload at 20:06 CEST, and processing completed. Version `1.0.3` was then created and saved with build `10051`, corrected German release notes, updated App Review notes, and manual release retained. Device smoke remains pending; `Add for Review` was not clicked.
- App Store Connect response for `1.0.2 (10051)`: **REJECTED BEFORE INGESTION** at 2026-08-05 19:42 CEST with errors `90186` (closed pre-release train) and `90062` (marketing version must be higher than approved `1.0.2`). No review submission or release action occurred.
- App Store Connect upload for `1.0.3 (10051)`: **SUCCEEDED** at 2026-08-05 20:06 CEST; Apple reported `Uploaded package is processing`. The non-fatal missing vendor-dSYM warnings for Firebase Firestore/gRPC binary frameworks remain; the app upload itself succeeded. No review submission or automatic release was triggered.
- App Store version `1.0.3`: **CREATED AND SAVED** on 2026-08-05 with build `10051`, German release notes, corrected App Review notes, and manual release selected. `Add for Review` was not clicked.
- Build `10050`: **SUPERSEDED BEFORE REVIEW** because its Music catalog was unintentionally restricted to Dangu. It was not submitted for review and must not be selected for submission.
- Build `10050` archive and App Store IPA export: **SUCCEEDED** on 2026-08-03; archive path `/Users/yangd.nashblank/.cache/skyos-release-10050/build/ios/Skydown-App-1.0.2-10050.xcarchive`, exported IPA `/Users/yangd.nashblank/.cache/skyos-release-10050/build/ios/export-10050/22kydwn.ipa`.
- Build `10050` App Store Connect upload: **SUCCEEDED** at 2026-08-03 22:19 CEST; Apple reported `Uploaded package is processing`. No review submission or automatic release was triggered.
- App Store version `1.0.2`: **CREATED AND SAVED** at 2026-08-03 22:43 CEST with build `10050`, German release notes, updated App Review notes, and manual release selected. `Add for Review` was not clicked.
- Build `10050` hygiene gates: fresh iOS simulator Debug build; Android Debug Kotlin compilation, shared tests/metadata compilation, Detekt, and Lint; 39/39 Functions Node tests; 92/92 Firebase emulator tests; release identity, localization, and brand-copy checks all **SUCCEEDED** on 2026-08-03 after the Firebase AI Logic client integration.
- Public privacy disclosure: **DEPLOYED AND LIVE-VERIFIED** on Firebase Hosting at 2026-08-03; only Hosting content was deployed.
- Historical 1.0.3 blockers were resolved for the successor submission: Firebase AI Logic was connected, App Store Connect accepted the 1.0.4 submission, and 1.0.3 was the live predecessor until 1.0.4 launched.

### Previous 1.0.1 Status

- Build `10049` archive and App Store IPA export: **SUCCEEDED** on 2026-08-03; archive path `/Users/yangd.nashblank/.cache/skyos-release-10049/build/ios/Skydown-App-1.0.1-10049.xcarchive`, exported IPA `/Users/yangd.nashblank/.cache/skyos-release-10049/build/ios/export-10049/22kydwn.ipa`.
- Build `10049` App Store Connect upload: **SUCCEEDED** at 2026-08-03 21:33 CEST; Apple reported `Uploaded package is processing`. No review submission or automatic release was triggered.
- Android `10042` signed release gate: **SUCCEEDED** on 2026-08-03; upload-ready AAB at `androidApp/build/outputs/bundle/release/androidApp-release.aab`.
- Android `10042` Google Play upload: **PENDING CREDENTIAL**; `SUPPLY_JSON_KEY` is unset and no local service-account JSON was found in the checked project/user configuration paths.
- Archive and App Store IPA export: **SUCCEEDED** for build `10048`; archive path `build/ios/Skydown-App-1.0.1-10048.xcarchive`, exported IPA `build/ios/export-10048/22kydwn.ipa`.
- Real-device regression: **SUCCEEDED** on the paired iPhone 16 Pro at 2026-07-29 23:08 CEST; Dangu opened Dangu and no JANNO navigation was present.
- App Store Connect upload: **SUCCEEDED** for build `10048` at 2026-07-29 23:11 CEST; Apple marked the build as **Verified**.
- App Store version: **DRAFT SAVED** for iOS `1.0.1` with build `10048`, professional German release notes, current review phone `+49 173 1545312`, fresh build-specific review notes and manual release after approval.
- Apple 2026 age-rating questionnaire: **SAVED** with the existing UGC/chat declarations, no social-media feed features and a calculated global rating of `4+`.
- Xcode reported missing vendor dSYMs for FirebaseFirestoreInternal, absl, grpc, grpcpp and openssl_grpc; the app package upload itself succeeded.
- App Review submission: **PENDING**; the draft is technically ready, but do not click **Add for Review** while App Store Connect still declares the commercial app developer a non-trader. Submit only after Apple accepts the confirmed DSA trader data/document evidence.

### Historical iOS Upload Status
- Archive build: SUCCEEDED for current build `10047` at `build/ios/Skydown-App-1.0-10047.xcarchive`.
- App Store Connect upload: SUCCEEDED for build `10047` at 2026-06-16 15:57 CEST; uploaded package is processing. App Review's 2026-06-16 Sign in with Apple and AI data-sharing message requires selecting build `10047`, adding the prepared review notes from `docs/store/apple-review-reply-10047.md`, and resubmitting the App Store version `1.0`.
- Apple Sign-In verification for build `10047`: Release simulator build installed fresh and launched on iPad Air 11-inch (M4), iPadOS 26.5 simulator; app opened to the interactive landing. Login social buttons now present the pre-auth Terms/Privacy and optional AI data-sharing consent sheet before Apple/Google provider auth, and fresh social users receive registration consent plus client/server profile bootstrap.
- Archive build: SUCCEEDED for current build `10046` at `build/ios/Skydown-App-1.0-10046.xcarchive`.
- App Store Connect upload: SUCCEEDED for build `10046` at 2026-06-15 14:42 CEST; uploaded package is processing. App Review's 2026-06-15 launch-unresponsive message requires selecting build `10046`, adding the prepared review notes from `docs/store/apple-review-reply-10046.md`, and resubmitting the App Store version `1.0`.
- Launch verification for build `10046`: Release simulator build installed fresh and launched on iPad Air 11-inch (M4), iPadOS 26.5 simulator; app opened directly to the interactive landing instead of waiting for the intro video path. `git diff --check` passed for touched launch/project files.
- Archive build: SUCCEEDED for current build `10045` at `build/ios/Skydown-App-1.0-10045.xcarchive`.
- App Store Connect upload: SUCCEEDED for build `10045` at 2026-06-14 01:41 CEST; uploaded package is processing. App Review's 2026-06-13 AI data-sharing message requires selecting build `10045`, adding the prepared review notes from `docs/store/apple-review-reply-10045.md`, and resubmitting the App Store version `1.0`.
- Archive build: SUCCEEDED for current build `10033` at `build/ios/22kydwn-1.0.0-10033-20260517.xcarchive`.
- App Store Connect upload: SUCCEEDED for current build `10033` at 2026-05-17 14:44 CEST; release owner confirmed the fresh tester rollout is out on 2026-05-17 CEST. Previous build `10032` is superseded by this fresh calculator/support-funnel candidate.
- Archive build: SUCCEEDED for current build `10030` at `build/ios/SkyOS-1.0.0-10030-20260512.xcarchive`.
- App Store IPA export: SUCCEEDED for current build `10030` at `build/ios/export-10030/SkyOS.ipa`.
- App Store Connect upload: SUCCEEDED for current build `10030` at 2026-05-12 13:15 CEST.
- Processing/status follow-up: release owner confirmed the app is out at 2026-05-12 13:24 CEST; continue monitoring App Store Connect status for build `10030`.
- Notes:
  - Target upload build `10033` contains the 22kydwn rename pass, premium Video production calculator, unified request/support sheet, and `submitAppRequest` backend callable.
  - Previous build `10031` upload used `build/ios/ExportOptions-app-store-upload-10031.plist` with `destination=upload` and `manageAppVersionAndBuildNumber=false`.
  - Target upload build `10030` is required because build `10029` does not contain the 2026-05-12 localization, notification, exact-alarm, and dependency hardening changes.
  - Upload used `build/ios/ExportOptions-app-store-upload-10030.plist` with `destination=upload` and `manageAppVersionAndBuildNumber=false`.
  - Keep `manageAppVersionAndBuildNumber=false` in ExportOptions for reproducible build-number control.
  - Xcode reported missing dSYMs for FirebaseFirestoreInternal, absl, grpc, grpcpp, and openssl_grpc during symbol upload; app package upload still succeeded.
  - Previous build `10026` uploaded successfully on 2026-05-06 for the artist page routing rollout.
  - Build `10026` supersedes `10025` after the Home-to-artist-page routing and exact MAVE/ThaDude public profile fixes.
  - Export/upload used `build/ios/ExportOptions-app-store-upload-10026.plist` with `manageAppVersionAndBuildNumber=false`; archive distribution output ended with `Upload succeeded` and `** EXPORT SUCCEEDED **`.
  - Xcode reported missing dSYMs for FirebaseFirestoreInternal, absl, grpc, grpcpp, and openssl_grpc binary frameworks during symbol upload; app package upload still succeeded.
  - Fresh iOS UI-test run on 2026-04-28 17:03-17:13 CEST passed on a newly created iPhone 17 simulator (`B8B0F386-8D3D-4390-81B6-2784B9E2FB20`, iOS 26.4.1 / 23E254a): 16 total tests, 12 passed, 4 intentionally skipped, 0 failures. Result bundle: `build/ios/Skydown-App-10018-ui-tests-fresh-20260428-170034.xcresult`.
  - During the fresh UI-test run Xcode emitted repeated `DebuggerLLDB.DebuggerVersionStore.StoreError error 0` / `no debugger version` warnings, but the test session completed and `xcodebuild` exited `0` with `** TEST SUCCEEDED **`; no LLDB/tooling hang reproduced.
  - Export/upload used `build/ios/ExportOptions-app-store-upload-10018.plist` with `manageAppVersionAndBuildNumber=false`; archive distribution metadata shows `uploadedBuildNumber` `10018` and upload event state `success`.
  - Xcode reported missing dSYMs for FirebaseFirestoreInternal, absl, grpc, grpcpp, and openssl_grpc binary frameworks during symbol upload; app package upload still succeeded.
  - Previous local archive path: `build/ios/SkyOS-1.0.0-10017-20260428.xcarchive`.
  - Export/upload used `build/ios/ExportOptions-app-store-upload-10010.plist` with `manageAppVersionAndBuildNumber=false`.
  - Build `10023` uploaded successfully on 2026-05-05, but was superseded by build `10024` for the legal/store-review date refresh.
  - Build `10022` uploaded successfully on 2026-05-04, but was superseded by build `10023` for the Music Hub duplicate-brand cleanup.
  - Build `10009` was archived and identity-checked locally on 2026-04-27, but its upload was intentionally stopped before success after the iOS Agent tap crash report; it was superseded by build `10010` at the time and by the current build `10029`.
  - Build `10008` uploaded successfully on 2026-04-27, but was superseded by build `10010` for the iOS Music Studio split fix and Agent tap hardening.
  - Export/upload for build `10008` used `build/ios/ExportOptions-app-store-upload-10008.plist` with `manageAppVersionAndBuildNumber=false`.
  - Xcode reported missing dSYMs for FirebaseFirestoreInternal, absl, grpc, grpcpp, and openssl_grpc binary frameworks during symbol upload; app package upload still succeeded.
  - A repeat upload for build `10007` was previously rejected as redundant, which indicates build `10007` already exists for version `1.0` / `1.0.0`.
  - Build `10007` was archived successfully on 2026-04-27.
  - The redundant-upload response for build `10007` means reusing the same build number will not work.
  - Build `10006` uploaded successfully on 2026-04-26 via `xcodebuild -exportArchive` with `destination=upload`.
  - Build `10005` uploaded successfully on 2026-04-26 via `xcodebuild -exportArchive` with `destination=upload`.
  - Xcode reported missing dSYMs for Firebase binary frameworks during symbol upload; app package upload still succeeded.
  - Previous build `10005` was superseded by build `10006` after the AI callable entitlement fix and smoke test.
  - Previous build `10004` was superseded by build `10005` for the public Video Hub player cleanup.
  - Previous build `10003` had resolved the Apple AppIcon alpha rejection (`90717`) by converting active AppIcon PNGs to opaque RGB.

### Google Upload Status
- Active upload candidate versionCode `10038` is the Android calculator UX hotfix. It passed the clean Android release gate at 2026-05-17 15:10 CEST, passed Google Play validate-only at 2026-05-17 15:13 CEST, and was uploaded to Google Play internal testing as a draft at 2026-05-17 15:27 CEST. Release owner confirmed the fresh tester rollout is out on 2026-05-17 CEST. This did not start a production rollout.
- Previous upload candidate versionCode `10037` passed the clean Android release gate at 2026-05-17 14:35 CEST, passed Google Play validate-only at 2026-05-17 14:46 CEST, and was uploaded to Google Play internal testing as a draft at 2026-05-17 14:47 CEST. It is superseded by `10038`.
- Release AAB build: SUCCEEDED for versionCode `10031`, but Google Play rejected validation because that versionCode had already been used.
- Active hotfix candidate versionCode `10034` passed release identity check and clean Android release gate locally at 2026-05-12 14:24 CEST.
- Fastlane `validate_android_internal` passed against Google Play for versionCode `10034` at 2026-05-12 14:26 CEST.
- Fastlane `upload_android_internal` uploaded versionCode `10034` to Google Play internal testing as a draft at 2026-05-12 14:28 CEST. This did not start a production rollout.
- Fastlane/Google Play validate-only promotion attempt for existing versionCode `10034` (`track=internal`, `release_status=completed`, `version_code=10034`, `rollout=1`, `skip_upload_aab=true`) failed safely at 2026-05-12 14:51 CEST with `Only releases with status draft may be created on draft app`; no edit was committed.
- Google Play API track read at 2026-05-12 14:52 CEST found internal `10034` as `draft`, internal `10033` as `completed`, and no production/beta/alpha releases.
- Google Play API track read at 2026-05-12 15:15 CEST found internal `10034` as `completed` and no production/beta/alpha releases.
- Owner approved widening at 2026-05-12 17:28 CEST. Fastlane/Google Play validate-only promotion attempts for `10034` from `internal` to `production` (`completed` and `draft`) and `beta` (`completed`) all failed safely with `FAILED_PRECONDITION`; no edit was committed and no public/closed rollout was started.
- Play API detail read after the failed widening attempt returned default language `de-DE`, uploaded bundle `10034` with SHA-256 `ba9adc71291d734bbc12b13114a953b30c2b99bf5b0e3002ec7932eacd65dd92`, production country availability `{}`, and beta/alpha country availability synced with production. Finish the Play Console setup/review/country availability tasks before retrying public or closed-track widening.
- Active upload candidate versionCode `10033` passed clean release gate locally at 2026-05-12 12:11 CEST.
- Fastlane `validate_android_internal` passed against Google Play for versionCode `10033` at 2026-05-12 13:11 CEST.
- Fastlane `upload_android_internal` uploaded versionCode `10033` to Google Play internal testing as a draft at 2026-05-12 13:12 CEST.
- Active upload candidate versionCode `10032` passed clean release gate locally at 2026-05-08 16:53 CEST.
- Fastlane `validate_android_internal` passed against Google Play for versionCode `10032` at 2026-05-08 16:56 CEST.
- Fastlane `upload_android_internal` uploaded versionCode `10032` to Google Play internal testing as a draft at 2026-05-08 16:58 CEST.
- Play upload automation: WORKING via Fastlane `upload_android_internal` when `SUPPLY_JSON_KEY` points at the local Play service-account JSON.
- Notes:
  - Fastlane used `release_status: draft`, so this did not start a production rollout.
  - VersionCode `10038` contains the Android calculator UX hotfix: fresh private/business context step on each sheet open plus visible private/business starting budgets.
  - VersionCode `10037` contains the premium Video production calculator, live quote breakdown, support/request submission flow, `submitAppRequest` backend integration, and the fresh post-App-Check CLI release wiring.
  - VersionCode `10036` carried the 22kydwn upload candidate before this fresh calculator/support-funnel rollout and is now superseded.
  - VersionCode `10034` supersedes `10033` as an Android internal hotfix candidate for German Payments/close-label copy only. It is completed on the Play internal track and passed a Play-installed tester smoke. Owner approved widening, but Play API blocks production/closed promotion until console prerequisites are resolved.
  - VersionCode `10033` is required for the 2026-05-12 release-hardening follow-up; previous draft `10032` is superseded.
  - VersionCode `10032` supersedes `10031` for the premium brand release prep upload after Play reported `10031` as already used.
  - VersionCode `10031` contains the premium music artist rollout with owner CRUD + rename flows and canonical artist ordering.
  - VersionCode `10029` contains the Home-to-artist-page routing and exact MAVE/ThaDude public profile fixes.
  - VersionCode `10028` contains the Android AI generated-visual display hotfix: robust base64/data-URL decoding, ByteArray-backed image rendering, and a fullscreen viewer assertion in Android UI-test code.
  - Earlier versionCode `10027` was uploaded to the Play internal draft at 2026-05-05 23:37 CEST and is superseded by this fresh versionCode `10028` rollout.
  - VersionCode `10015` was previously confirmed online/visible by the release owner on 2026-04-27.

## 2026-05-06 Verification Log

1. Android AI visual client now decodes returned image payloads robustly, including data-URL-prefixed, wrapped, and URL-safe base64 payload variants.
2. Android AI message rendering now uses Coil `AsyncImage` directly from generated image bytes instead of eager `BitmapFactory` decoding in the message bubble.
3. Android fullscreen visual viewer now receives the same generated image byte payload and renders it through Coil.
4. Android UI-test component coverage now asserts that tapping a generated visual opens the fullscreen viewer.
5. Android debug Kotlin compile passed via `./gradlew :androidApp:compileDebugKotlin`.
6. Android debug instrumentation Kotlin compile passed via `./gradlew :androidApp:compileDebugAndroidTestKotlin`.
7. Android `versionCode` bumped to `10028` for the generated-visual display hotfix.
8. Android clean release gate passed for version `1.0.0` / versionCode `10028`; AAB and APK were rebuilt at 2026-05-06 00:27 CEST.
9. Android AAB SHA-256 for versionCode `10028`: `12ef439aa7f79022d8d701ab4d9015f29dd4e3b164e5cd6df8456235ec509d42`.
10. Android APK SHA-256 for versionCode `10028`: `2dc995d87e5792de8f721e83711cdbbf14c2876d554fa17b5b1f2b6c3a08901f`.
11. Fastlane `validate_android_internal` passed against Google Play for versionCode `10028` at 2026-05-06 00:29 CEST.
12. Fastlane `upload_android_internal` uploaded versionCode `10028` to Google Play internal testing as a draft at 2026-05-06 00:31 CEST.
13. Artist page routing hotfix was committed and pushed to `main`: Home Artist Page action now opens Yang D. Nash directly, and MAVE / ThaDude use exact provided Instagram and Spotify artist profiles across iOS, Android, shared music lookup, and production Firestore.
14. Production Firestore `artistPages/zweizwei-mave` and `artistPages/zweizwei-thadude` were updated with the exact Instagram and Spotify links provided for MAVE and ThaDude.
15. Production real-data guard test passed via `node --test functions/tests/production-real-data-guard.test.js`.
16. Android debug Kotlin compile passed via `./gradlew :androidApp:compileDebugKotlin`.
17. Android debug instrumentation Kotlin compile passed via `./gradlew :androidApp:compileDebugAndroidTestKotlin`.
18. iOS Debug simulator build passed via `xcodebuild -project 'Skydown App.xcodeproj' -scheme 'Skydown App' -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath build/XcodeBuild-ArtistRouting build`.
19. Android `versionCode` bumped to `10029` and iOS build number bumped to `10026` for a device-visible artist page routing rollout.
20. Release identity preflight passed for iOS `SkyOS 1.0.0 (10026)` and Android `SkyOS 1.0.0 (10029)`.
21. Android clean release gate passed for version `1.0.0` / versionCode `10029`; AAB and APK were rebuilt at 2026-05-06 08:35 CEST.
22. Android AAB SHA-256 for versionCode `10029`: `977f97fb7b591fb22ba273b37884da6289684ec940d4d383f1c1d91f9f516eed`.
23. Android APK SHA-256 for versionCode `10029`: `491ae8587f419cbeadb125544c54a5109d31be131e0590cd25c9749f22056bf1`.
24. Fastlane `validate_android_internal` passed against Google Play for versionCode `10029` at 2026-05-06 08:58 CEST.
25. iOS archive build `10026` succeeded at `build/ios/SkyOS-1.0.0-10026-20260506.xcarchive`, and release identity re-check passed against the archive.
26. iOS build `10026` uploaded to App Store Connect successfully at 2026-05-06 08:43 CEST via `xcodebuild -exportArchive`; uploaded package is processing. Xcode reported missing vendor dSYMs for Firebase/gRPC binary frameworks, but the app package upload still succeeded.
27. Fastlane `upload_android_internal` uploaded versionCode `10029` to Google Play internal testing as a draft at 2026-05-06 09:00 CEST.

## 2026-05-05 Verification Log

1. Android `versionCode` bumped to `10024` for the Music Hub / localization follow-up.
2. Music Hub canonical artist order is aligned across iOS and Android: `Janno`, `Mave`, `Tangajoe007`, `Yang D. Nash`, `ThaDude`.
3. The duplicate top `22 Music`/Zweizwei social destination was removed, so the Music Hub shows only the five canonical artist entries.
4. Android release resources now include all configured app locales (`en`, `de`, `es`, `fr`, `it`, `ja`, `nl`, `pl`, `pt`, `tr`) instead of packaging English only.
5. Android release compile passed via `./gradlew :androidApp:compileReleaseKotlin`.
6. iOS Release simulator build passed via `xcodebuild -project 'Skydown App.xcodeproj' -scheme 'Skydown App' -configuration Release -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build`.
7. Android clean release gate passed for version `1.0.0` / versionCode `10024`; AAB and APK were rebuilt at 2026-05-05 03:30 CEST.
8. Android AAB SHA-256 for versionCode `10024`: `d08c9775212bf9a21b78d03c3e00574676ef5f2243d29e4fd37436257e07deca`.
9. Android APK SHA-256 for versionCode `10024`: `379f02b71841e5866bdb8dd4bc7f32cf3bfa7dc447e95f004fa3d6df8fbd8dd4`.
10. Fastlane `validate_android_internal` passed against Google Play for versionCode `10024` at 2026-05-05 03:48 CEST.
11. Fastlane `upload_android_internal` uploaded versionCode `10024` to Google Play internal testing as a draft at 2026-05-05 03:50 CEST.
12. iOS build number bumped to `10023`; archive succeeded at `build/ios/SkyOS-1.0.0-10023-20260505.xcarchive`.
13. iOS build `10023` uploaded to App Store Connect successfully at 2026-05-05 03:54 CEST via `xcodebuild -exportArchive`; uploaded package is processing. Xcode reported missing vendor dSYMs for Firebase/gRPC binary frameworks, but the app package upload still succeeded.
14. Android `versionCode` bumped to `10025` so already-installed `10024` devices receive a real Play/App update.
15. Stale Android `music_instagram_hub_*` resources for the removed `22 Music` entry were deleted; release APK/AAB string scan found no `22 Music`, `22 Musik`, or `@zweizwei_music` remnants.
16. Android clean release gate passed for version `1.0.0` / versionCode `10025`; AAB and APK were rebuilt at 2026-05-05 04:23 CEST.
17. Android AAB SHA-256 for versionCode `10025`: `0d42b3ed244334896f4044f9b6231624e41a0781aa1364ae6d502a3dec50bd46`.
18. Android APK SHA-256 for versionCode `10025`: `9ccba604bb04a404eeeea0d6447f4843c106a78d6691e1fc8ce2c9c81ada1ada`.
19. Fastlane `validate_android_internal` passed against Google Play for versionCode `10025` at 2026-05-05 04:25 CEST.
20. Fastlane `upload_android_internal` uploaded versionCode `10025` to Google Play internal testing as a draft at 2026-05-05 04:27 CEST.
21. Shopify `syncShopifyMerch` and `listShopifyCollections` were redeployed with `SHOPIFY_ADMIN_ACCESS_TOKEN` attached as a Firebase secret dependency.
22. Functions/rules test suite passed locally on 2026-05-05 (`npm --prefix functions run test`, 82/82 passing).
23. Meta OAuth config in `adminConfig/metaOAuth` was refreshed with the current Graph token; server-side checks passed for Instagram Business Discovery, connected Instagram Business account, and Facebook Page.
24. Legal/Privacy/Terms last-updated labels were aligned to `5. Mai 2026` across iOS, Android, Functions defaults, and static web pages.
25. Production Firestore `appConfig/legalContent` was set to `lastUpdatedLabel = 5. Mai 2026` and verified live in project `skydown-a6add`.
26. iOS build number bumped to `10024`; Release simulator build passed and archive succeeded at `build/ios/SkyOS-1.0.0-10024-20260505.xcarchive`.
27. Release identity preflight passed for iOS `SkyOS 1.0.0 (10024)` and Android `SkyOS 1.0.0 (10026)`.
28. Android clean release gate passed for version `1.0.0` / versionCode `10026`; AAB and APK were rebuilt at 2026-05-05 18:30 CEST.
29. Android AAB SHA-256 for versionCode `10026`: `c0ae42bb63272c07e85458bc95fc0e6dfec954b445c290e3d03aa60705f44dee`.
30. Android APK SHA-256 for versionCode `10026`: `b39b96964db2c765a99593233bda7414ea2fa2c4811927cd4a1f8f07fec2a8b6`.
31. Fastlane `validate_android_internal` passed against Google Play for versionCode `10026` at 2026-05-05 18:32 CEST.
32. Fastlane `upload_android_internal` uploaded versionCode `10026` to Google Play internal testing as a draft at 2026-05-05 18:33 CEST.
33. iOS build `10024` uploaded to App Store Connect successfully at 2026-05-05 18:57 CEST via `xcodebuild -exportArchive`; uploaded package is processing. Xcode reported missing vendor dSYMs for Firebase/gRPC binary frameworks, but the app package upload still succeeded.
34. AI generated visuals can now be opened full-screen on Android and iOS; Android preview/save UX and iOS full-screen cover/share-save UX were added.
35. Android `versionCode` bumped to `10027` and iOS build number bumped to `10025` for the AI visual fullscreen reroll.
36. Release identity preflight passed for iOS `SkyOS 1.0.0 (10025)` and Android `SkyOS 1.0.0 (10027)`.
37. Android clean release gate passed for version `1.0.0` / versionCode `10027`; AAB and APK were rebuilt at 2026-05-05 23:29 CEST.
38. Android AAB SHA-256 for versionCode `10027`: `258ba35b312a9e787b6efbbf47ea1ab472cca7d8bce48e00e8574711945af742`.
39. Android APK SHA-256 for versionCode `10027`: `67fff098fa41c2839ad950dff94d4da948f872beb67e2b178c82ced7ae8c941a`.
40. Fastlane `validate_android_internal` passed against Google Play for versionCode `10027` at 2026-05-05 23:34 CEST.
41. Fastlane `upload_android_internal` uploaded versionCode `10027` to Google Play internal testing as a draft at 2026-05-05 23:37 CEST.
42. iOS archive build `10025` succeeded at `build/ios/SkyOS-1.0.0-10025-20260505.xcarchive`, and release identity re-check passed against the archive.
43. iOS build `10025` uploaded to App Store Connect successfully at 2026-05-05 23:40 CEST via `xcodebuild -exportArchive`; uploaded package is processing. Xcode reported missing vendor dSYMs for Firebase/gRPC binary frameworks, but the app package upload still succeeded.

## 2026-05-04 Verification Log

1. Release identity bumped for the latest prompt-progress rollout: iOS `SkyOS 1.0.0 (10022)` / `com.skydown.ios`; Android `SkyOS 1.0.0 (10023)` / `com.nash.skyos`.
2. Release identity preflight passed after archive creation: iOS archive path `build/ios/SkyOS-1.0.0-10022-20260504.xcarchive`; Android AAB/APK version matched `1.0.0 (10023)`.
3. Android clean release gate passed for version `1.0.0` / versionCode `10023`; AAB and APK were rebuilt at 2026-05-04 21:58 CEST.
4. Android AAB SHA-256 for versionCode `10023`: `a016d55546621e036dcc4cfff4263c07528246a1427b0dfd8218316e7edeaba0`.
5. Android APK SHA-256 for versionCode `10023`: `ffe39d9ee6a10f7b6a39551cfc8814c0226169540472c17c31ed7f9561073ed1`.
6. iOS archive build `10022` succeeded at `build/ios/SkyOS-1.0.0-10022-20260504.xcarchive`; archived Localizable strings include `Agent braucht Aufmerksamkeit`, `Erneut versuchen`, and matching English fallback strings.
7. iOS build `10022` uploaded to App Store Connect successfully at 2026-05-04 23:01 CEST via `xcodebuild -exportArchive`; uploaded package is processing. Xcode reported missing vendor dSYMs for Firebase/gRPC binary frameworks, but the app package upload still succeeded.
8. Fastlane `validate_android_internal` passed against Google Play for versionCode `10023` at 2026-05-04 23:06 CEST.
9. Fastlane `upload_android_internal` uploaded versionCode `10023` to Google Play internal testing as a draft at 2026-05-04 23:10 CEST.
10. Backend state before client rollout: `skydownAgent` and Firestore rules were deployed after Meta/social setup; sanitized health check showed Instagram Business Discovery and Facebook Page Graph both live.
11. This rollout is required for device-visible UI/asset updates: app logo refresh, social analytics copy/badges, Spotify public metadata fallback wording, Shopify collection cleanup, AI/Founder Briefing real-data guards, and the new AI/Agent prompt-progress indicators.

## 2026-04-30 Verification Log

1. Release identity preflight passed: iOS `SkyOS 1.0.0 (10020)` / `com.skydown.ios`; Android `SkyOS 1.0.0 (10021)` / `com.nash.skyos`.
2. Android clean release gate passed for version `1.0.0` / versionCode `10021`; AAB and APK were rebuilt at 2026-04-30 03:31 CEST.
3. Android AAB SHA-256 for versionCode `10021`: `321acb96607b2a8ba1803c1e185cab96da7f519fd858221a8c9b6fb31cd5ed4c`.
4. Android APK SHA-256 for versionCode `10021`: `25325466a90c0d471e9fa17ca874cd15c2dc93348f54ad1e9fdc16abe254316a`.
5. Fastlane `validate_android_internal` passed against Google Play for versionCode `10021` at 2026-04-30 03:33 CEST.
6. Fastlane `upload_android_internal` uploaded versionCode `10021` to Google Play internal testing as a draft at 2026-04-30 03:35 CEST.
7. iOS archive build `10020` succeeded at `build/ios/SkyOS-1.0.0-10020-20260430.xcarchive`.
8. iOS build `10020` uploaded to App Store Connect successfully at 2026-04-30 03:35 CEST via `xcodebuild -exportArchive`; uploaded package is processing.
9. This refreshed binary includes the post-`10019` Agent prompt UX: new prompted runs start a new conversation, follow-up input continues the current thread, and keyboard dismissal is wired across the Agent surfaces.

## 2026-04-29 Verification Log

1. Release identity preflight passed: iOS `SkyOS 1.0.0 (10019)` / `com.skydown.ios`; Android `SkyOS 1.0.0 (10020)` / `com.nash.skyos`.
2. Android clean release gate passed for version `1.0.0` / versionCode `10020`; AAB and APK were rebuilt at 2026-04-29 22:56 CEST.
3. Android AAB SHA-256 for versionCode `10020`: `824315ec528060a8fa50ac300e1dabc0cc572c3991567f238f2efc67a67b0439`.
4. Android APK SHA-256 for versionCode `10020`: `5a69342abe396636895e875e43f14104ce8efb7867fc0e6dd641b5b5a3cdc5dd`.
5. Fastlane `validate_android_internal` passed against Google Play for versionCode `10020` at 2026-04-29 22:59 CEST.
6. Fastlane `upload_android_internal` uploaded versionCode `10020` to Google Play internal testing as a draft at 2026-04-29 23:01 CEST.
7. iOS archive build `10019` succeeded at `build/ios/SkyOS-1.0.0-10019-20260429.xcarchive`.
8. iOS build `10019` uploaded to App Store Connect successfully at 2026-04-29 23:02 CEST via `xcodebuild -exportArchive`; uploaded package is processing.

## 2026-04-28 Verification Log

1. Android clean release gate passed for version `1.0.0` / versionCode `10018` and verified with `aapt2` from local Android SDK.
2. Android AAB SHA-256: `937ec888da21cf842100e5a77b87c5d4324674493c7bf5931b69f12495f1c5ae`.
3. Android APK SHA-256: `e17573dd72b9731ec87a373d4f788d49ddb0e88c7dc83c2fafc1d7b766afa32b`.
4. Firebase Secret Manager check confirmed the required Cloud Functions secrets exist in `skydown-a6add`: `SMTP_CONNECTION_URL`, `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, `SHOPIFY_ADMIN_ACCESS_TOKEN`, `MANUS_API_KEY`, `XAI_API_KEY`, `AGENT_RUN_CALLBACK_SECRET`, and `SKYOS_WORKFLOW_SECRET`.
5. Release identity preflight passed after aligning this runbook with current source identity: iOS `SkyOS 1.0.0 (10018)` / `com.skydown.ios`; Android `SkyOS 1.0.0 (10018)` / `com.nash.skyos`.
6. Fastlane `validate_android_internal` passed against Google Play for versionCode `10018`.
7. Fastlane `upload_android_internal` uploaded versionCode `10018` to Google Play internal testing as a draft.
8. Fresh iOS UI-test run passed on a newly created iPhone 17 simulator (`B8B0F386-8D3D-4390-81B6-2784B9E2FB20`, iOS 26.4.1 / 23E254a): `xcodebuild test -project "Skydown App.xcodeproj" -scheme "Skydown App" -configuration Debug -destination "id=B8B0F386-8D3D-4390-81B6-2784B9E2FB20" -only-testing:"Skydown AppUITests" -resultBundlePath "build/ios/Skydown-App-10018-ui-tests-fresh-20260428-170034.xcresult" -derivedDataPath "build/DerivedData/Skydown-App-10018-ui-tests-fresh-20260428-170034" CODE_SIGNING_ALLOWED=NO`.
9. iOS UI-test result: PASS, 16 total tests, 12 passed, 4 intentionally skipped due missing `SKYOS_RUN_LIVE_*` App-Check flags, 0 failures; raw log: `build/ios/Skydown-App-10018-ui-tests-fresh-20260428-170034.log`.
10. Relevant UI-test tooling note: repeated `DebuggerLLDB.DebuggerVersionStore.StoreError error 0` / `no debugger version` warnings appeared during launches, but the run completed without hang and ended with `** TEST SUCCEEDED **`.
11. Release identity preflight passed after the fresh UI-test run: iOS `SkyOS 1.0.0 (10018)` / `com.skydown.ios`; Android `SkyOS 1.0.0 (10018)` / `com.nash.skyos`.
12. iOS build `10018` uploaded to App Store Connect successfully at 2026-04-28 17:17 CEST via `xcodebuild -exportArchive`; archive metadata records `uploadedBuildNumber` `10018`, upload event state `success`, and uploaded package processing started.
13. Android local release artifact verify passed after iOS upload; current local hashes: AAB `f84be7d63da70b92c458b4a264a0700825a14693eb677d45c4d3e40af48173c4`, APK `38531fd872dfb5cd7291f6f7f99332eae163ad3c71ee9ad7782fccc4e6ed979c`.
14. Android `versionCode` was bumped from `10018` to `10019` for a fresh post-17:00 Play upload.
15. Android clean release gate passed for version `1.0.0` / versionCode `10019`; artifacts were rebuilt at 2026-04-28 17:32 CEST.
16. Android AAB SHA-256 for versionCode `10019`: `af61d25c91edcfa91db8dd2e8bfaeedd13ae32d051e853ed3c13daee0062ff83`.
17. Android APK SHA-256 for versionCode `10019`: `865dc4790c7e7073f9c5f44ae3f19e7640da7c18e02a20a54d5848a35cc74772`.
18. Fastlane `validate_android_internal` passed against Google Play for versionCode `10019` at 2026-04-28 17:33 CEST; log: `build/android-10019-validate-20260428-1733.log`.
19. Fastlane `upload_android_internal` uploaded versionCode `10019` to Google Play internal testing as a draft at 2026-04-28 17:34 CEST; log: `build/android-10019-upload-20260428-1734.log`.
20. Final release identity preflight passed: iOS `SkyOS 1.0.0 (10018)` / `com.skydown.ios`; Android `SkyOS 1.0.0 (10019)` / `com.nash.skyos`.

## 2026-04-27 Verification Log

1. Android clean release gate passed for version `1.0.0` / versionCode `10016` and verified with `aapt2` from local Android SDK.
2. Android AAB SHA-256: `99e4d4840005e3d0eb686937f53224e6198f72a63e33f81ef5f861889f0d74f3`.
3. Android APK SHA-256: `a058b9d56e4814bfa521e16205effc399035e5ebf6caa5e837103ab945fd94c9`.
4. iOS Release build passed with code signing disabled for compile validation.
5. iOS Debug simulator build passed after the Music Studio split fix and Agent tap hardening.
6. iOS UI screenshot test passed through the Agent tap path and waited for `agent.screen.root`.
7. iOS build `10010` archived at `build/ios/SkyOS-1.0.0-10010-20260427.xcarchive`; archive identity verified as `SkyOS` / `com.skydown.ios` / `1.0.0` / `10010`.
8. iOS build `10010` uploaded to App Store Connect successfully at 2026-04-27 23:48 CEST; uploaded package is processing.
9. Previous iOS build `10008` uploaded to App Store Connect successfully; build `10009` was superseded before successful upload; that pass used build `10010`, now superseded by current build `10029`.
10. Local CI gate passed: shared tests, Android lint, Functions tests, Firestore rules tests, and Storage rules tests.
11. Detekt passed with `./gradlew detektAll --no-daemon`.
12. Release identity preflight passed: iOS `SkyOS 1.0.0 (10010)` / `com.skydown.ios`; Android `SkyOS 1.0.0 (10016)` / `com.nash.skyos`.
13. Store screenshot folders contain 7-frame iPad/phone/fold/iPhone sets. Play-compliant Android phone exports were added at `screenshots/final/google-play/android-phone/` (`1242x2424`, no alpha), iPad screenshots were exported at `screenshots/final/ipad/` (`2064x2752`, no alpha), and Google Play listing graphics were exported under `docs/assets/google-play/`.

## Execution Log (Direct Upload Run)

Historical 2026-04-26 upload notes retained for traceability; current upload targets are listed above.

1. Deployed AI callable fix to Firebase Functions (`authorizeAiUsage`, `generateAiText`, `generateAiVisual`, `skydownAgent`) -> deploy complete.
2. Rebuilt Android release bundle (`./gradlew :androidApp:bundleRelease`) -> `BUILD SUCCESSFUL` for versionCode `10014`.
3. Rebuilt iOS archive (`xcodebuild archive`) -> `ARCHIVE SUCCEEDED` for build `10006`.
4. Exported iOS IPA (`xcodebuild -exportArchive` with `destination=export`) -> `EXPORT SUCCEEDED`.
5. Uploaded iOS build `10006` to App Store Connect (`xcodebuild -exportArchive` with `destination=upload`) -> `EXPORT SUCCEEDED`; uploaded package is processing.
6. Play upload via CLI was not rerun because `SUPPLY_JSON_KEY` is still unset and no service-account JSON was found locally; upload the AAB manually or rerun Fastlane after exporting the service-account JSON path.

## Post-Upload Hardening Notes

- iOS app privacy manifest added at `Skydown App/PrivacyInfo.xcprivacy` for first-party `UserDefaults` usage.
- Android Spotify OAuth token, refresh token, and PKCE verifier storage hardened with Android Keystore-backed AES-GCM encryption and legacy plaintext preference migration.
- Android native Play Billing purchase flow now waits for the Play Billing purchase callback before treating the subscription as complete or cancelled.
- Android Play Billing Library upgraded from `7.1.1` to `8.3.0`; `queryProductDetailsAsync` migrated to the PBL 8 `QueryProductDetailsResult.productDetailsList` API.
- Android custom-scheme entry points are limited to Spotify auth and checkout return hosts.
- Android UI-test launch extras are ignored in non-debuggable builds, so release builds cannot be started into mock data or a local fixture user through exported Activity extras.
- Android release manifest explicitly removes SDK-injected advertising ID / AdServices permissions.
- Public privacy/terms pages no longer expose beta placeholders or "not final before release" wording.
- iOS and Android in-app legal defaults now use the same operator/contact baseline as the public legal pages.
- App Check defaults are set to enforce in code; verify production runtime config does not override them back to monitor/soft-fail.
- Public Video Hub now opens a focused player/reel instead of showing a scrollable public video list; owner-only video ordering, Home feature control, and deletion remain in the admin/premium control sheet.
- Android Music Hub uses a real lazy scroll surface so new sections can grow without blocking the page.
- AI Bot/Agent surfaces use the FAB-driven prompt sheet; the persistent inline input is removed from the AI chat screen.
- AI Bot/Agent chat surfaces now sit directly on the shared SkyOS atmosphere background instead of a separate gradient panel.
- Server-side AI authorization now requires an active Pro/Creator entitlement for non-staff users before provider calls are released; owner/admin accounts remain staff-gated with internal limits.
- Android Google Sign-In was smoke-tested on the Pixel 9 emulator after adding the local debug OAuth SHA1 client to `google-services.json`.
- App Check callable flow was smoke-tested after registering the current Android Studio emulator debug token; `generateAiText` returned a real response and Cloud Logging showed `AI usage authorized`.

## Backend Deployment Log

- Firebase project binding added in `.firebaserc`: `skydown-a6add`.
- Dry-run passed on 2026-04-25:
  - `npx firebase-tools deploy --dry-run --non-interactive --project skydown-a6add --only firestore:rules,storage,functions`
- Live deploy passed on 2026-04-25:
  - `npx firebase-tools deploy --non-interactive --project skydown-a6add --only firestore:rules,storage,functions`
- Firestore index deploy passed on 2026-04-25:
  - `npx firebase-tools deploy --non-interactive --project skydown-a6add --only firestore:indexes`
- Firestore index deploy passed on 2026-05-17:
  - `npx -y firebase-tools@latest deploy --non-interactive --project skydown-a6add --only firestore:indexes`
  - Added the `reminders` collection-group composite index for `status ASC` + `scheduledAt ASC` so `processDueReminders` can run without the post-release `FAILED_PRECONDITION` index error.
- Deployed surfaces:
  - Cloud Firestore rules
  - Cloud Firestore composite indexes for AI FAQ review revert, denied AI usage reporting, featured public video lookup, and due reminder processing
  - Firebase Storage rules
  - Cloud Functions, including account deletion purge hardening, App Check callable gate updates, AI membership/admin functions, and `validateManusApiKey` auth protection.
- Firestore rules cleanup:
  - Removed unsupported `rules.List.all(...)` usage from `artistPages.studioPriceList` validation.
  - `studioPriceList` is now bounded to 12 list entries in Rules; app-side readers still only materialize valid `{title, detail, price}` entries.
- Owner Auth fallback check:
  - Firebase Auth export check on 2026-04-25 found the fixed owner account and confirmed `emailVerified=true`.
- AI callable hotfix:
  - Deployed on 2026-04-26 to `authorizeAiUsage`, `generateAiText`, `generateAiVisual`, and `skydownAgent`.
  - Fixed invalid Firestore event payloads when canonical AI entitlement fields such as provider/productId are absent.
  - Post-deploy Android emulator smoke test returned a real SkyOS AI response instead of `INTERNAL`.
- AI subscription gate:
  - Deployed on 2026-04-26 to `authorizeAiUsage`, `generateAiText`, `generateAiVisual`, and `skydownAgent`.
  - Non-staff users now need an active Pro/Creator entitlement before AI provider calls are authorized.
  - Owner/admin access remains staff-gated with internal routing and limits.

## Metadata and URLs to Fill In Console

Use **HTTPS URLs** hosted from `site/` (Firebase Hosting):

- Firebase default host: **`https://skydown-a6add.web.app`**
  - Privacy: `https://skydown-a6add.web.app/privacy.html`
  - Terms: `https://skydown-a6add.web.app/terms.html`
  - Support: `https://skydown-a6add.web.app/support.html`
  - Home: `https://skydown-a6add.web.app/`

If you map a custom domain in Firebase Hosting, swap the hostname but keep **`/privacy.html`**, **`/terms.html`**, **`/support.html`** (or update redirects alongside `firebase.json`).

Do not submit with undeployed domains or placeholders.

## App Review Notes (Apple)

Suggested review note text:

`SkyOS is the public product name. Internal package and repository naming may still contain Skydown identifiers.`

`Test account (if required): <email> / <password-or-test-flow>.`

`Core user flow for review: Launch app -> sign in/sign up -> access AI workspace, media tabs, and membership/settings surfaces.`

`If subscription products are attached, use Apple sandbox test users for purchase/restore verification.`

## Release Notes

### iOS "What to Test" / TestFlight notes
- NICMA MUSIC and NICMA STUDIO now open as separate iOS Music pages, matching Android.
- Agent mode startup is hardened so tapping Agent opens the surface before live task/note observers attach.
- Unified first-session growth tracking events across startup, onboarding, signup, and first value.
- Stability and trust cleanup across launch and public-facing support/legal surfaces.
- The intro video can be replayed from the landing screen and closed at any time without delaying normal startup.
- Video Hub player flow replaces the public video list; owner controls stay admin-only.
- General reliability and navigation polish.

### Google Play release notes
- Unified first-session growth tracking events across startup, onboarding, signup, and first value.
- Stability and trust cleanup across launch and public-facing support/legal surfaces.
- The intro video can be replayed from the landing screen and closed at any time without delaying normal startup.
- Video Hub player flow replaces the public video list; owner controls stay admin-only.
- General reliability and navigation polish.

## Post-Release Monitoring

Run these checks from the shipped store builds, not from local debug builds:

1. Install iOS `1.0.1 (10048)` from TestFlight and confirm Dangu opens Dangu, JANNO opens JANNO, and back navigation returns to the Music Hub.
2. Replay the intro from the landing screen, close it early, and confirm the normal landing returns immediately.
3. Confirm the in-app imprint shows `Nguyen Phuong Ngoc Anh`, the Hamburg address, `skydownent@gmail.com`, and `+49 173 1545312`.
4. For an Android rollout, install versionCode `10041` from the intended Play test channel and repeat the Artist and Legal smoke.
5. Watch Crashlytics for new fatal/non-fatal clusters for the first 2 hours, then again after 24 hours.
6. Verify Analytics/Firebase events for app open, onboarding, signup/login, AI use, membership views, purchase/restore outcomes, and first value.
7. Verify one successful auth path, one AI text path, Music, Video, Shop/Orders, Settings legal/support, notification permission, and one reminder notification.
8. Confirm StoreKit/Google Play subscription metadata, pricing, entitlement unlock, and restore behavior from sandbox/license-test users before widening rollout.
9. Record any console review messages or policy warnings here before increasing distribution.

### 2026-05-12 Device Smoke Attempt

- Android basic smoke: PASS on device `SM_F946B` / `RFCW70AHR6X`. Installed package `com.nash.skyos` reports `versionName=1.0.0`, `versionCode=10033`, `targetSdk=36`, installer `com.android.vending`, and `lastUpdateTime=2026-05-12 13:20:09`. Launch succeeded, `com.nash.skyos/.MainActivity` stayed foreground, UI dump showed `SkyOS` / `WILLKOMMEN`, notification app-op is `allow`, and captured Logcat had no `FATAL EXCEPTION` / `AndroidRuntime` crash lines after launch.
- Android expanded navigation smoke: PASS on the Play-installed `10033` artifact. Checked Music, Video, Merch, KI, More menu, Settings, Datenschutz/Privacy content, Orders, and Payments. Each surface rendered expected user-visible labels and the app process stayed alive with no app-specific Logcat fatal/crash lines during the checks.
- Android post-release finding: the released German Android Payments screen renders `Stripe` as `Streifen` in the provider title. This is not a crash or store-blocking policy issue, but it is a brand/copy defect. Local source was corrected after release in `androidApp/src/main/res/values-de/strings.xml`; before uploading a hotfix, bump Android `versionCode` above `10033`, rebuild, and upload a new Play artifact.
- Android post-release text hotfix validation: `./gradlew :androidApp:lintRelease` passed after correcting German `Stripe`, `common_close`, and `order_action_close` strings.
- Android hotfix upload: PASS for versionCode `10034`. `./scripts/release_identity_check.sh` and `./scripts/android_release_gate.sh` passed; AAB SHA-256 is `ba9adc71291d734bbc12b13114a953b30c2b99bf5b0e3002ec7932eacd65dd92`, APK SHA-256 is `0d7a2ee20b2ff6f1013aa0aecd3cd3197aa7cda727865204579f75568429c40b`. AAPT resource dump confirmed German `settings_payment_method_stripe = Stripe`, `common_close = Schließen`, and `order_action_close = Schließen`. Google Play validation passed and versionCode `10034` was uploaded to internal testing as a draft at 2026-05-12 14:28 CEST; no production rollout was started. A later API check confirmed `10034` completed on the internal track, with no production/beta/alpha release.
- Android Play Store availability check: at 2026-05-12 15:02 CEST, Samsung Fold `SM_F946B` / `RFCW70AHR6X` was connected by USB. Play Store opened `market://details?id=com.nash.skyos` and showed `com.nash.skyos (unreviewed)` with buttons `Deinstallieren` and `Öffnen`, but no `Aktualisieren`. Installed package still reports Play-installed `versionCode=10033`, so `10034` is not tester-available yet.
- Android Play Store recheck: at 2026-05-12 15:15 CEST, Google Play API had advanced internal `10034` to `completed`, but Android Package Manager on the Samsung Fold still reported `package:com.nash.skyos versionCode:10033`, `installerPackageName=com.android.vending`, `lastUpdateTime=2026-05-12 15:15:04`. The Play Store page still showed `Öffnen`, not `Aktualisieren`, through 15:20 CEST. Local release APK badging confirmed the candidate artifact itself was `versionCode=10034`.
- Android Play-installed hotfix smoke: PASS at 2026-05-12 17:17 CEST on Samsung Fold `SM_F946B` / `RFCW70AHR6X`. Android Package Manager reports `com.nash.skyos` `versionCode=10034`, `versionName=1.0.0`, `installerPackageName=com.android.vending`, `lastUpdateTime=2026-05-12 17:03:47`. The installed base APK badging reports `versionCode='10034'`, and the installed German split confirms `settings_payment_method_stripe = Stripe`, `common_close = Schließen`, and `order_action_close = Schließen`. Smoke covered launch/main shell, Merch, Musik, Video (screenshot evidence `build/android-10034-video-final.png` because UIAutomator idle detection is blocked by the active video surface), KI account gate, Settings, Datenschutz, and Orders. Recent Logcat scan had no `FATAL EXCEPTION` / app crash signature.
- iOS basic smoke: PASS on `iPhone von Yang D. Nash` / `9FFBA1FD-0734-5E66-9A33-A07D00BF5A54`. Device is paired, connected over USB, Developer Mode is enabled, and lock state reports `unlockedSinceBoot=true`. Installed app list reports `SkyOS` / `com.skydown.ios` / `1.0.0` / build `10030`. Launch of `com.skydown.ios` succeeded, and the process list showed `/Skydown App.app/Skydown App` running after launch (confirmed again at 2026-05-12 13:51 CEST with PID `682`).
- iOS expanded store-build navigation smoke: PASS at 2026-05-12 14:12 CEST using a destination-artifacts XCUITest runner against the already-installed `com.skydown.ios` store/TestFlight artifact. Result bundle: `build/ios/StoreSmokeDerived/Results-store-installed-navigation.xcresult`. Summary: iPhone 16 Pro / iOS `26.4.2`, 1 test executed, 1 passed, 0 failed. Checked launch/main shell, Merch, Music, Video, AI, Settings, and Privacy/Datenschutz visibility, with kept screenshots `store-smoke-01-shell` through `store-smoke-06-settings-legal`. The temporary `com.skydown.iosUITests.xctrunner` app was removed afterward, and `SkyOS` remained installed as `1.0.0 (10030)`.
- iOS note: `iPhone von Darinka` still has the superseded `SkyOS 1.0.0 (10029)` installed and should not be used as release-build evidence until updated to build `10030`.

## Manual Remaining Tasks

1. Confirm final legal approval for public privacy/terms wording.
2. Confirm final production domain and replace URL placeholders in App Store Connect and Play Console.
3. Verify subscription product setup status for iOS build `10047` and Android versionCode `10040` in the tester channel before widening beyond internal testing.
4. Update production Firestore `appConfig/legalContent` and `appConfig/commerceSettings` if old remote operator/legal values still exist.
5. Firestore/Storage rules were deployed on 2026-04-25; fixed owner Firebase Auth account was verified with `emailVerified=true`.
6. Verify data safety/privacy forms reflect actual SDK usage:
   - Auth/account: email, user ID/login state, account identifiers.
   - App activity/analytics: app open, onboarding, signup, membership views, plan selection, purchase/restore outcomes. These are linked to the signed-in UID in `recordAiMembershipEvent`; Android also logs selected events through Firebase Analytics.
   - Purchases/subscriptions: StoreKit/Google Play product IDs, transaction or purchase references, entitlement/restore status.
   - User content: profile data, uploads, AI prompts/outputs, media/gallery selections and support/workflow requests where a user submits them.
   - Device/app data: app version, platform, security/App Check/abuse signals, Firebase installation or app instance identifiers. Advertising ID and AdServices permissions are intentionally removed from Android release manifests.
   - Not used by current binaries: precise/coarse location, camera capture, microphone, contacts, calendar. Photo/video selection uses system pickers; Android `WRITE_EXTERNAL_STORAGE` is capped to API 28 only for saving generated images.
7. Upload and map final screenshot sets for iPhone, iPad, and Android phone form factors. Use `screenshots/final/ipad/` for iPad, `screenshots/final/google-play/android-phone/` for Play phone screenshots, and `docs/assets/google-play/` for the Play icon/feature graphic.
8. Set age rating/content rating questionnaires in both consoles.
9. Build numbers are current for the App Review follow-up: iOS build `10047` and Android `10040` are the active project/upload candidates. Previous iOS uploads below `10047` are superseded for App Review.

Use `docs/release/store-console-submission-worksheet.md` while filling App Store Connect and Google
Play Console. It contains reviewer notes, Data Safety/App Privacy draft categories, Exact Alarm
status, public URL values, and the localization language decision for this RC.

### 2026-05-12 Local Release Audit Addendum

- Release owner confirmed the app is out at 2026-05-12 13:24 CEST; post-release monitoring is active.
- Localization guard passed after moving the reported Settings literals into localized resources.
- iOS `Localizable.strings` files validate with `plutil -lint`.
- Release identity check passed after the build identity bump to iOS `SkyOS 1.0.0 (10030)` / `com.skydown.ios` and Android `SkyOS 1.0.0 (10033)` / `com.nash.skyos`, including the new local iOS archive.
- iOS App Store export passed without uploading; IPA SHA-256 is `53763455354820e7945abd3868f97dcd6fc2a89910843e3d9a96efd1a59d9b7f`.
- iOS App Store Connect upload succeeded for build `10030` at 2026-05-12 13:15 CEST; package processing started. Xcode still reported missing dSYMs for FirebaseFirestoreInternal, absl, grpc, grpcpp, and openssl_grpc, but the app package upload succeeded.
- Store screenshot audit passed.
- Fresh Android release gate passed for versionCode `10033`; AAB SHA-256 is `231b6c5819e1ecb05822a852fefde98695d9855b30ac40ab679960d04bd112f7`, APK SHA-256 is `73ea590606f1ca093dfa30ba87e59da092e60a2d4c7dffb9fedbb4602587dfb7`.
- Google Play `validate_android_internal` passed and `upload_android_internal` uploaded versionCode `10033` as an internal-testing draft at 2026-05-12 13:12 CEST. This did not start a production rollout.
- Android hotfix versionCode `10034` passed release identity, clean release gate, Google Play validation, internal draft upload at 2026-05-12 14:28 CEST, internal track completion at 2026-05-12 15:15 CEST, and Play-installed Samsung Fold smoke at 2026-05-12 17:17 CEST. This did not start a production rollout.
- Final Android APK permission dump confirms `targetSdkVersion 36` and no `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` permission.
- Full local CI gate passed after the build identity bump: shared tests, Android lint/detekt, Functions syntax build, 36 Node tests, and 86 Firestore/Storage rules tests. The run still warns that local Node is `v24.13.1` while Functions declares Node `22`.
- Android exact-alarm release risk removed from source by dropping `SCHEDULE_EXACT_ALARM`; reminders now use the inexact `setAndAllowWhileIdle(...)` scheduling path.
- Cold-launch notification prompts removed; notification permission is now requested from contextual settings/notification flows, while iOS only registers at launch if permission already exists.
- Functions dependency lockfile was updated with non-breaking audit fixes (`firebase-admin` `13.9.0`, `fast-uri` `3.1.2`, `fast-xml-builder` `1.2.0`, `uuid` `11.1.1`, `@tootallnate/once` `2.0.1`). Full audit is reduced from 27 to 24 findings; production-only audit is reduced from 23 to 20 findings. Remaining production findings are no-fix transitive chains through Genkit / OpenTelemetry / Google Cloud and must be accepted or tracked separately before public production.
- Broader localization audit still reports legacy hardcoded UI literals. For the fastest RC, keep store metadata languages limited to reviewed languages, recommended English and German, or complete a full 10-language UI localization pass before public production.

## Go/No-Go Checklist

- [x] Release owner confirmed fresh tester rollout is out
- [x] iOS build `10043` archived locally
- [x] iOS build `10043` uploaded to App Store Connect
- [x] Android release `10040` built and verified locally
- [x] Android hotfix `10034` built, verified, validated, and uploaded to Play Console internal testing as a draft
- [x] Android hotfix `10034` Play API status verified as internal `completed`; no production/beta/alpha rollout exists
- [x] Android hotfix `10034` Play internal track completed and Play-installed tester smoke passed
- [x] Basic post-release launch smoke passed on Android `10033` and iOS `10030`
- [x] Android post-release functional navigation smoke passed from the Play-installed `10033` artifact
- [x] iOS post-release functional navigation smoke passed from the installed store/TestFlight `10030` artifact
- [ ] Privacy, terms, support URLs point to final public domain
- [ ] Legal text approved for store/public use
- [ ] Subscription metadata, pricing, and restore behavior validated
- [ ] Data safety/privacy questionnaire completed and consistent with app behavior
- [ ] Content/Age rating completed
- [ ] Screenshots and listing metadata complete in target languages, including uploaded iPad and Google Play assets
- [x] Play Console review/submission completed so Android hotfix `10034` leaves draft state
- [x] Android hotfix `10034` Play-installed tester smoke passed after it becomes available

## Exact Next Clicks: App Store Connect

1. Open [App Store Connect](https://appstoreconnect.apple.com/).
2. Go to **My Apps** -> select/create app for bundle `com.skydown.ios`.
3. Open **TestFlight** tab.
4. Confirm build `10043` is processed and available.
5. Open **App Store** -> **iOS App 1.0** and select build `10043` in the app version's **Build** section.
6. Enable production Firebase `appConfig/paymentMethods.aiSubscriptions` before review:
   - `enabled = true`
   - `iosCreatorProductId = com.skydown.ai.creator`
   - `iosStudioProductId = com.skydown.ai.studio`
   - `iosAppAppleId = 6761268946`
7. Remove optional promoted IAP images/promotions for `com.skydown.ai.creator` and `com.skydown.ai.studio`, or replace them with the unique `store-assets/in-app-purchases/*-promotional-1024.png` assets.
8. Confirm Paid Apps Agreement is active under **Business**.
9. Confirm the Creator and AI Studio subscriptions have complete metadata, pricing, review screenshots, subscription group, and country/region availability.
10. Attach `build/review-10043/apple-review-5.2.3-evidence-pack-10043-SIGNED.zip` in **App Review Information**.
11. Add the app version and any ready IAP/subscription products to the draft submission, then click **Submit for Review**.
12. Keep production/public changes aligned with the confirmed release scope; do not widen rollout without explicit approval.

## Exact Next Clicks: Google Play Console

1. Open [Google Play Console](https://play.google.com/console/).
2. Select app with package `com.nash.skyos`.
3. Go to **Dashboard** and resolve any remaining setup tasks that block wider rollout.
4. Go to **Store presence** and complete store listing fields.
5. Go to **App content** and complete:
   - Privacy policy URL
   - Data safety
   - Ads declaration (if applicable)
   - Content rating questionnaire
6. Go to **Pricing and availability** and select target production countries/regions. API read currently returns empty production country availability.
7. Go to **Monetize** for in-app products/subscriptions validation.
8. Go to **Release** -> **Production**. If **Create new release** is disabled, follow the listed Play Console blocker.
9. Use versionCode `10040` from the app bundle library, review release notes, and continue to **Preview and confirm**.
10. If the page shows **Errors summary**, expand it and resolve the required items before rollout.
11. If changes land in **Publishing overview**, send the ready changes for review there and record the resulting status.
12. Keep public changes aligned with the confirmed release scope; the API validation has not committed any production/closed release.

Google references for the console flow: [Prepare and roll out a release](https://support.google.com/googleplay/android-developer/answer/9859348/prepare-and-roll-out-a-release?hl=en-GB), [Set up an internal test](https://support.google.com/googleplay/android-developer/answer/9845334?hl=en), and [Publishing overview/review control](https://support.google.com/googleplay/android-developer/answer/9859654?hl=en).
