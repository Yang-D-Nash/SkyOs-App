# Skydown — app-wide user-flow audit

Started 3 November, continued 4 November 2026. Local SSD/main only.

## Outcome and meaning of the evidence

This pass prioritizes reliable outcomes over additional visual effects. It maps the eight product
areas and corrects concrete failures found in reachable flows. It is **not** a complete native
end-to-end acceptance, a security certification, a measured design/performance review or a claim
of 1:1 iOS/Android feature parity. No honest completion percentage can be inferred from source
checks or test counts alone.

The owner approved targeted local state/emulator tests using simulated data only. There were no
real model calls, messages, payments, consent changes, external submissions, provider emails/pushs,
installations, deployments, Git pushes or Store operations. Firestore tests ran on localhost with
`demo-*` projects; provider/Auth dispatches were fakes. Already submitted real operations are not
rolled back by suppressing their late UI callbacks.

Evidence levels below: **source** = inspected wiring/guards; **memory** = production state/helpers
with injected responses or compile-only SDK shims; **emulator** = local Firestore transactions,
rules/listeners and simulated providers. None alone proves native gestures, real SDK behavior,
shipping, payment, push delivery or provider/account availability.

## Product-flow matrix

| Area and path | Checked behavior / correction | Evidence in this pass | Still needs acceptance |
| --- | --- | --- | --- |
| Entry → Home/Music/Video/Shop | Direct entry choices remain reachable; intro replay stays explicit, not a forced wait | Source: native arrival views and existing source guards | Actual guest/login/navigation, first launch, deep links, interrupted startup |
| Optional help → topic → back/next | Restored topic index is clamped after catalog changes; Android reduced motion now suppresses page fades | Production reading-position helper tests on Swift/Kotlin; source guard | Native restoration, focus, large text, TalkBack/VoiceOver |
| Home → Music → artist → work | Selected identity, retry, stale-result and queued presentation rules remain consistent | Swift music/catalog production-state memory suites; selected JVM suites | Real catalog freshness, streams, external links, actual player focus/seek |
| Artist → video → return | Authoritative removal differs from cache uncertainty; filters/context and paused work remain distinct | Swift ArtistVideoCatalog/VideoHub-selection and preview-controller memory checks; JVM suites | Actual YouTube availability/embed restrictions, native back/rotation |
| Catalog → variant/size → add | Exact variant eligibility and save-before-publish remain guarded; confirmation is only cart addition | Existing variant/cart memory/JVM tests; source guards | Current live catalog completeness, all images/colorways, native size controls |
| Cart → checkout → return/recover | Android no longer permits quantity/remove mutation during submission/recovery/unresolved checkout; extreme deltas are bounded | New cart-mutation policy JVM tests; Swift checkout memory suites | Hosted provider return, process death/Keychain, real payment/webhook reconciliation |
| Owner order → preparing/ordered/shipped | Tracking/state/revision checks and private costs stay separated from customer order data | Backend pure tests and local fulfillment rules/transaction/realtime tests | Actual POD order, real invoice, email/push delivery and refunds |
| Chat list → conversation → send/reconnect | Account epochs, cancellation, draft retention and first-snapshot/reconnect behavior checked | Swift direct-chat memory suite; JVM cancellation/epoch tests; local realtime/rules tests | Two actual devices, keyboard, background notifications, real network transitions |
| Support → create → list | Acknowledged creation is not falsely reported as failed when the following list read fails | New native support memory cases on both platforms | Real callable response loss; remaining owner assignment/close refresh coupling |
| Support conversation → send → refresh | iOS separates send acknowledgement from read failure; unsafe transcript access still fails closed | Swift production support-store memory suite; local support-handler tests | Native conversation lifecycle and actual support staffing |
| KI/Agent → request → result | Existing active phases drive activity; errors/blocked/reconnect/completion remain distinct | Source guards; request/account JVM tests | Actual provider streaming, cancel/partial response UI, published price/entitlement behavior |
| Tasks/notes → create/edit/refresh | iOS task listeners/reads now reject old account generations; Android task/note callbacks are context-bound | Actual iOS TaskStore with memory compile modules; JVM productivity-context test | Real Firestore latency, all native editing/deletion failures, cross-device conflicts |
| iOS inline task/note → save failure | Fields no longer clear unconditionally after `try?`; duplicate submission gated; newer text preserved | Source/compile verification; underlying state tests | Native UI fault injection; Android uses Home quick-create, not identical inline forms |
| Reminder → prepare/save | Existing duplicate, error, request and account-recovery rules rerun locally | Selected reminder-creation JVM tests and source guard | Actual scheduling, permission changes, timezone/OS background delivery |
| Studio → calculator → contact request | Account/request-bound completion; failed contact drafts retained; Android re-entry no longer discards quote | New Swift production submission-store checks and six Android ViewModel tests | Real request/backend idempotency and external contact opening; no booking implied |
| Studio segment → project → quote | Stale project choices from another segment cannot silently use the wrong rate | Production calculator state tests | Owner catalog/rate validity and native presentation |
| Profile → edit/gallery → account change | Existing draft, listener removal, old upload rejection and foreign deletion rejection checked | Actual iOS profile ViewModel memory suite; JVM profile/session tests | OS picker, uploads, profile saves, reauthentication and complete deletion |
| Settings → KI consent → save/failure | Synchronous duplicate gate, canonical account lease, isolated completion and independent toggle draft | Four new gate JVM tests and source wiring guard | Full Settings ViewModel/SDK/device transition; other legacy account paths |
| Owner → roles/quotas → concurrent save | Current revision/fence and claim-projection boundaries checked; stale account replies rejected | Swift role/membership stores; JVM owner-session/editor tests; Firestore emulator | Real Auth/claims propagation, every owner editor and entitlement restore |
| KI budget/subscription → reserve/deny | Concurrent final-slot and duplicate reservation, private ledger and stopped-provider gates checked | Twelve local budget/reservation emulator cases with fake generation | Provider billing accuracy, actual deployed limits and StoreKit/Play purchases; not a global euro invoice cap |
| Notification → target/read/deduplicate | Account/token ownership, final quota slot, stale targets, privacy and source-event deduplication checked | Local notification API/rules/dispatch tests | Actual APNs/FCM acceptance, device receipt/tap and notification permissions |
| Owner briefing → report/cost signal | Existing source guards remain; stale owner responses tested through store boundaries | Source and role/session memory evidence only | Real billing snapshot completeness/freshness, Activepieces/report usefulness and live cost reconciliation |

## Concrete corrections delivered

1. **Checkout selection freeze:** Android UI and ViewModel now use a focused policy to reject
   edits while selection is committed to an active/unresolved checkout. This does not authorize payment.
2. **Acknowledgement versus refresh:** support creation on both clients and iOS message sending
   no longer turn confirmed writes into apparent failures solely because a following read failed.
3. **Private productivity state:** iOS task observation/refresh and eight Android task/note result
   paths discard previous account-generation responses; signed-out task writes are rejected.
4. **Creation draft recovery:** reachable iOS task/note forms retain failed or newer text and
   block duplicate submission rather than clear fields after a swallowed exception.
5. **Studio request lifecycle:** native lead handling is bound to request and account context;
   private contact data is cleared on account replacement, late receipts cannot wipe a new draft,
   and Android does not reset a quote merely on re-entry. Stale cross-segment project picks are rejected.
6. **Active consent flow:** Android Settings saves bind operation identity and canonical session,
   preserve unrelated draft edits and prefer refreshed canonical state over an old response.
7. **Optional-tour recovery:** invalid restored reading positions cannot index outside the current
   topic catalog; Android's page transition respects reduced movement.

Focused technical notes: [commerce](../commerce-flow-audit-2026-11-03.md),
[active consent](../settings-ai-consent-flow-audit-2026-11-04.md),
[motion scope/cost boundaries](../design/skydown-lottie-pilot-2026-11-03.md).

## Reproducible local evidence

Build/test logs for this pass started under
`/Volumes/SkyOS-Workspace/IDE/CI-2026-11-03/flow-audit/` despite the continuation after midnight.
The Studio memory log is under `IDE/CI-2026-11-04/production-lead-memory.log`.

- `emulator-roles-notifications.log`: **28/28** local cases passed.
- `emulator-ai-budget.log`: **12/12** local cases passed; generation/provider callbacks are fake.
- `emulator-chat-fulfillment.log`: **21/21** local cases passed, including two local realtime
  participants, block/reassignment denial and customer tracking updates without private costs.
- `commerce-finance-local.log` (one directory above): **18/18** backend pure cases passed.
- `roles-membership.log`, local profile run, `music-reference.log`, `artist-catalog.log`,
  `chat-ai-audit/all-swift-checks.log` and Studio submission tests cover production state with
  memory adapters/shims. They do not run real native UI or Firebase Auth/Keychain.
- `android-tests-build-final.log`: **151/151** JVM cases passed across 25 selected classes, with
  no errors/skips; Android Kotlin/resources and Detekt succeeded. The first run passed 149/150:
  an old artist-list expectation omitted the already intentional NICMA MUSIC entry. Production
  catalog data was not changed to satisfy the test; its expectation was corrected and a new case
  now checks the aliases, deduplication, dedicated artist page and existing Spotify identity.
- `ios-build.log`: full unsigned Debug build for a generic iOS device succeeded. The known
  AppIntents metadata-extraction hint remains non-blocking; this was not a store archive or install.
- `static-final.log`: all **58** device-free source checks and Apple resource/plist syntax passed;
  whitespace diff check also passed. None proves native interaction, visual parity or live security.

Reusable commands (read their headers for exact mock and output boundaries):

```sh
bash scripts/tests/run-commerce-flow-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-11-03/commerce-flow-memory
bash scripts/tests/run-chat-ai-audit-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-11-03/chat-ai-audit
bash scripts/tests/run-production-lead-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/production-lead-memory
bash scripts/tests/run-roles-membership-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-11-03/flow-audit/roles-membership
```

`scripts/tests/firebase-flow-audit.json` is a separate localhost-only Firestore configuration
on port 8189, with no Functions/Hosting deployment and no UI listener. The tests use `demo-*`
projects and fail closed without the emulator. The normal production Firebase config is unchanged.
Do not run the broad deploy, seed, cleanup or live e2e scripts as part of this audit.

## Remaining priorities — not hidden by green checks

1. **P0 release acceptance:** actual account/login/delete and role transitions; real hosted
   checkout/return/unknown outcomes; StoreKit/Play restore; provider/server reconciliation. These
   require separate controlled acceptance and must not be inferred from fake transports.
2. **P1 native experience:** physical keyboard/back/focus, huge text/screen readers, scroll and
   landscape, offline/background/foreground, two-device chat, actual image/video/player behavior,
   rendering/energy. Source compilation is not a visual sign-off.
3. **P1 remaining parity:** Android Agent inline productivity differs from iOS; full owner catalog
   CRUD/price planning and other legacy Settings paths are not accepted by this targeted pass.
4. **P1 remaining recovery:** support-owner assignment/close still couple mutation and subsequent
   list refresh; task/note toggle/delete feedback and all other editor failures need further native
   checks. Do not auto-retry uncertain writes or call an exception proof of server failure.
5. **P1 owner operating truth:** billing export/import, briefing completeness, actual invoices,
   shipping/mail/push readiness and current live catalog contents need their own sources/permissions.
   No new paid infrastructure or universal spending guarantee was introduced here.

The delivery matrix remains open at the native/provider acceptance layer. This report closes
specific code defects and records evidence; it does not declare every screen or every possible
user interaction complete.
