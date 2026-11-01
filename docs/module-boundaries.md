# Modular development contract

## Branches are not modules

Current owner decision: only `main`, locally and on GitHub. Changes are cohesive commits on main; no permanent music/shop/AI branches. A future short-lived branch is possible only when explicitly requested and should merge back before deletion. Modules share one integrated source tree; branch divergence is not a substitute for architecture.

## Dependency direction

Presentation → feature state/use cases → repository/adapter contract → infrastructure implementation.
Domain rules are independent of presentation and do not construct Firebase/provider SDKs. Composition roots wire these layers, not implement workflows. Existing violations are migration work, not examples to copy.

| Responsibility | Current location | Rule |
| --- | --- | --- |
| iOS presentation | `Skydown App/Views/` | SwiftUI/forms/components; no new direct IO in views |
| iOS feature state | `ViewModels/` and current shop `*Store.swift` | Account-bound state, loading/error/conflict orchestration |
| iOS infrastructure | `Services/` and current shop upload/store adapters | Auth/Firestore/Storage/Functions through focused interfaces |
| Android presentation | `androidApp/.../ui/screen`, `ui/component` | Compose and UI state binding |
| Android feature state | `androidApp/.../ui/viewmodel` | Coroutine ownership, cancellation and session isolation |
| Android infrastructure | `androidApp/.../data`, `data/repository` | Firebase/provider transport and serialization |
| Shared contracts | `shared/src/commonMain` | Platform-independent contracts/models/use cases; no Android/Swift UI dependencies |
| Backend feature modules | `functions/src/{payments,requests,security,...}` | Pure validation separate from infrastructure-injected handlers |
| Backend composition | `functions/index.js` | Function exports and dependency wiring; progressively extract remaining legacy logic |

## Feature ownership

Maintain separate responsibilities for home, music, video/gallery, profile/auth, AI, catalog, checkout/payment, manual fulfillment and financial reconciliation. Features consume explicit contracts, not each other's screen/ViewModel internals. Shared visual tokens belong in the existing design system, while prices/taxes/order transitions do not.

## Enforced today

`scripts/check_shop_boundaries.mjs` covers the newly modularized native shop files and two manual-fulfillment backend files. Per-file budgets: 450 native lines / 250 backend lines. Designated IO adapters only; retired Shopify client files and active settings references cannot return. Direct legacy mutation callbacks cannot return to order cards. Presentation/domain imports are additionally checked by layer.

The guard is targeted text inspection, not whole-repository dependency analysis. Splitting a file solely to evade a limit is not acceptable. CI runs the static guard and JS syntax checks with read-only permissions, timeout and obsolete-run cancellation. Existing test jobs remain configured; skip directives and operator verification decisions must be explicit.

## Architecture checkpoints and remaining work

The dated entries below are migration checkpoints, not a current assertion that every historical
gap remains open. In particular, older "Android missing" and deployment notes must not override
the latest [execution evidence](modernization-execution-checklist.md). The current whole-app
presentation scope and unaccepted journeys are tracked in
[the whole-app delivery matrix](design/SKYDOWN_WHOLE_APP_DELIVERY_2026-11-01.md).

Shared presentation checkpoint (2026-11-01, local): Android panels now distinguish explicit
`Cinematic` and `Quiet` appearances, corresponding to the existing SwiftUI surface roles.
Shared state panels and inputs use quiet reading planes; brand surfaces retain cinematic defaults.
Custom field-label/support slots retain responsibility for their own semantics. These components
do not own validation rules, retries, persistence or authorization. Compilation/source checks do not
establish native accessibility, visual parity or completion of every consuming screen.

- Music-preview handoff checkpoint (2026-11-01, local): one feature session is wired at app scope,
  not constructed by Home/Music/Artist cells. iOS `Models/Music/MusicPreviewController.swift`
  owns SDK-free transition/identity rules; `Services/Music/MusicPreviewSession.swift` bridges
  observable/account state; `Utilities/Audio/AudioPlayManager.swift` owns AVFoundation and existing
  media coordination. Android `ui/model/MusicPreviewSession.kt` owns the IO-injected state machine,
  `data/music/AndroidMusicPreviewPlayer.kt` the Media3 adapter, the focused ViewModel its lifetime,
  and `MusicPreviewSessionHost.kt` app/route/preview wiring. Browsing does not dispose playback;
  video/external/background/root handoff pauses without automatic return playback. Paused/failed
  work remains distinguishable and controllable. No background service or new provider authority.
  Focus, native seek/cancellation, actual playback, device/storage latency and visual acceptance
  remain separate evidence; see the current execution checklist.
- Cart addition checkpoint (2026-11-01, local): iOS `MerchCartAddition` and Android
  `MerchCartSelectionPolicy` own local selection eligibility. Typed feedback is post-add on both
  platforms. `CheckoutResumeStore.commitCartAddition` and `AppCartStore`'s injected
  `MerchCartAdditionCommit` preserve save-before-publish and account/generation gates; actual
  secure device persistence stays in existing adapters. This is not server payment authority,
  general writer-queue/ACID proof or a new asynchronous storage implementation. The hosted resume
  destination allowlist now belongs to `CheckoutResumeRecord.validatedCheckoutURL`.

- Music/Artist video presentation now borrows its feature-owned iOS `ArtistVideoCatalogViewModel`;
  child sections do not create or cancel competing observers. A local content revision distinguishes
  completed empty updates from loading/failure transitions. Native clip rows share focused
  presentation leaves, and SDK-free music-entry decisions separate selection from viewport intent.
  Approved memory tests/source contracts are recorded in `modernization-execution-checklist.md`;
  native lifecycle/gesture behavior and Firebase billing effects still require separate evidence.

- KI-Verlauf trennt SDK-freie Lese-/Wartungsverträge, gemeinsamen Firestore-Codec, rein lesenden Cursor-Adapter, account-/auswahlgebundenes Window und gemeinsame Ladeaktionen für Bot/Agent. Präsentation merged Teilseiten und darf kein vollständiges Replace oder Pruning auslösen. Vollständige Bereinigung bleibt im Wartungsadapter, parallele/wiederholte Scans sind lokal für 15 Minuten zusammengefasst. `check_ai_boundaries.mjs` prüft diese gezielten Grenzen samt Source-/Zeit-/Session-Indexes. Kein globaler Kosten-/Aufbewahrungsnachweis; Indexrollout, Mehrgeräte-/Löschkonflikte und Android-Parität offen. Siehe ai-history-window-2026-10-17.md.

- Checkout-Wiederaufnahme trennt versionierte Auswahl/Verträge, Keychain-Persistenz, serverlesende Zahlungsprüfung, separaten Request-Recovery-Transport und accountgebundenen Resume-Store. CartView komponiert die Status-/Recoverykarte, CartViewModel delegiert Persistenz/Reconciliation. Backend-Start/Recovery, atomare Bestell-/Finanz-/Bestands-Persistenz, terminaler V2-Anfrageabschluss und SDK-freie Request-Policy sind fokussierte Module; der Einstieg verdrahtet nur. Der Abschluss setzt einen Marker unter derselben Request-ID, statt Bestellungen zu stornieren oder aus einem leeren Lookup auf Nichtzahlung zu schließen. `check_reliability_boundaries.mjs` bewacht gezielte Grenzen, V2-Start-/Abschlussvertrag, Provider-Wiederholungsvertrag und KI-Accumulator-Lebensdauer. Keine neue Zahlungsautorität im Client; funktionale Sicherheits-/Providerabnahme und Android-Parität bleiben offen. Siehe core-reliability-2026-10-17.md und checkout-request-recovery-2026-10-17.md.

- Nutzerchat besitzt eigene SDK-freie Verträge, accountgebundene iOS-Services/Stores und native Präsentation; separate Backendmodule für Nachrichten, reportbegrenzte Owner-Moderation und operationsgebundene Löschbereinigung. `check_chat_boundaries.mjs` prüft gezielte Schichtgrenzen und standardmäßig geschlossene Freischaltung. Keine allgemeine Owner-Nachrichtenlesefunktion. Android, Push/Ungelesen, Support-/Aufbewahrungsentscheidung und funktionale Sicherheitsabnahme bleiben offen; siehe direct-chat-2026-10-17.md. Keine Liveaktivierung.

- Manual order listing uses an injected `ManualMerchOrderListing` contract. Manual fulfillment uses an injected `ManualMerchFulfillmentRepository` for server reads, revision-checked saves, history and notification records. Their Firebase implementations live under Services/Order; records under Models/Order have no database SDK dependency. Stores retain account/session orchestration, not query construction or snapshot mapping.
- Catalog mutations use injected `MerchCatalogWriting`: category/reordering/archive operations in `MerchCatalogWriter.swift`, product serialization and atomic public/private writes in `MerchProductWriter.swift`. Realtime listeners/mapping use injected `MerchCatalogReading` in `MerchCatalogReader.swift`, with SDK-free events/private-cost records. Store validation still runs before writes. Auth changes invalidate the store permanently, cancel observation, clear data and close editor/export drafts; queued responses are checked against the bound account. Cache/pending snapshots do not authorize editing. Local document fingerprints (`MerchCatalogVersion`) compare the full loaded product and private-cost document inside the save transaction; category save/delete and product archive also compare their loaded document. Tokens are not persisted. Visible-product save reads its category within the transaction. Rules remain the authority; preventing category deletion concurrent with a new product assignment still requires a server-owned reference protocol and remains open.
- Existing stores/adapters remain under Views/Shop to avoid a mass move while consolidating. Relocate them into feature state/Services only with reference/build review.
- Large Settings/Music/Video surfaces and Functions entry point still need gradual decomposition.
- Settings uses value/binding/callback-based presentation modules guarded by `check_settings_boundaries.mjs`. The 01.11.2026 role-guide extraction adds SDK-free entry-driven native views: iOS `SettingsAdminRoleGuideCard` and Android `SettingsRoleGuide`. Role descriptions are supplied by the parent; these views do not authorize or mutate roles. Existing design components and tokens remain in use. The roots still contain legacy orchestration (roughly 5,831 iOS / 7,248 Android lines); ceilings of 5,840 / 7,250 are migration ratchets, not architectural completion. The new presentation modules have 60 / 80-line budgets.
- Android catalog now has an SDK-free price contract/mutation/repository, account-bound editor state and a fixed-path Firestore gateway: public prices and private costs are CAS-checked/written together; category slug/media metadata and explicit success callbacks are present. Targeted JVM and local Rules/transaction tests are documented in android-catalog-prices-2026-10-31.md. Full category hide/delete reference protocol, pricing planner/currency/publication/finance parity, refunds, private receipts and true cost reconciliation remain open; this is not a deployment or device acceptance.
- Android manual fulfillment now has SDK-free records/contract, a Firebase repository, account-bound ViewModel and Compose dialog with a dedicated ViewModelStore. Full Android catalog CRUD parity remains open. `check_android_fulfillment_boundaries.mjs` enforces these targeted layer/size boundaries; no runtime/security proof is implied.
- Secret scanning, dependency automation, branch protection and aggregate spending limits need their own verified configuration; no such external account changes were made here.

## Required feature handoff

Artist-creation recovery follow-up (01.11.2026, local): SDK-free `ArtistCreationAttempt`
policies decide whether an unchanged draft may clear after a confirmed result. Native create
cards await async/suspend Boolean results, block duplicate taps and retain failure/edited drafts.
Root adapters keep existing save transport and gate results with owner revision/UID (iOS) or
session lease (Android). Android's create card is now separate from its existing editor.
Eight Swift policy assertions and eight assertions in one targeted Android JUnit test passed;
this does not establish full native A→B→A or offline acceptance. The earlier immediate-clear
limitation below is superseded by this step, not by the original modular extraction.

Settings batch follow-up (01.11.2026, local): Android artist editors retain their existing
draft keys/callbacks in `SettingsArtistEditors.kt`; role labels are supplied rather than read
from a private root extension. The existing pure artist-document-ID helper is retained, not
replaced by direct IO. Creation still clears the name after its callback, not confirmed async
save; recovery is separate work. `SettingsAdminNavigation.kt` owns existing area metadata/key
resolution and presentation; `SettingsAppearanceChoice.kt` owns appearance selection visuals.
iOS `SettingsQuotaPlanSelection` binds the existing draft and receives plan labels from its
editor. Budgets are 280/220/120/80 lines; root ratchets are 5,700 / 5,945. Authorization,
request lifetimes and backend writes were not moved into these presentation modules.

Settings admin follow-up (01.11.2026, local): native `SettingsAdminCapabilities` views render
existing feature-assignment drafts through bindings/callbacks. The user editor retains draft
ownership, role eligibility and saving. Android's owner-command presentation and private signal
button now live in `SettingsOwnerCommandCenter.kt`, with explicit status/actions and no owned
state or IO. Budgets are 60/70 lines for capability views and 230 for the command module;
root ratchets are 5,745 / 6,405. This is not a server authorization change or a functional
account-transition acceptance; previous checkpoints below retain their historical limits.

Settings payment presentation follow-up (01.11.2026, local): Android payment-provider,
Stripe-configuration and bank-transfer cards are now focused feature modules, matching the
existing iOS separation. `SettingsBadge` and `SettingsToggleRow` are feature-owned leaves;
they do not depend on the Settings composition root. Supplied callbacks retain the existing
transport/authorization ownership. No new logging or credentials persistence is introduced.
Per-module budgets are 90-170 lines; current root ceilings are 5,765 / 6,590. iOS owner-console
identity belongs to `SettingsPresentationRoute.swift`, not to a new navigation framework.

Settings selection/routing follow-up (01.11.2026, local): Android segment/selectable surfaces
live in `SettingsSelectionSurfaces.kt` with supplied values/content/actions and no owned state
(140-line budget). iOS sheet/image-editor identities live in `SettingsPresentationRoute.swift`
(80-line budget); IDs and cases are preserved, while actual presentation remains in the root.
Root ratchets are now 5,775 iOS / 7,070 Android lines. These extractions do not alter permissions,
persist drafts or introduce a navigation framework; earlier checkpoints below are historical.

Settings input follow-up (01.11.2026, local): Android's two compatibility wrappers now live
in `ui/screen/SettingsInputFields.kt` (120-line ceiling), not in the root. They delegate to
the existing `SkydownPremiumTextField`; keyboard/focus behavior and binding parameters are
preserved. iOS `SettingsKeyboard.dismiss()` lives beside its existing input wrappers.
Current root sizes are roughly 5,826 / 7,160 lines, with ratchets tightened to 5,830 / 7,165.
These are input/presentation changes, not new validation, authorization or persistence logic.

Rollen-/Membership-Testgrenze (31.10.2026): iOS-Rollenstate lebt in
`ViewModels/Settings/ManagedUsersStateStore.swift`, Firebase-Mapping/Transport bleiben im
bisherigen `Services/Auth/AdminUserManagementStore.swift`. Membership hat einen SDK-freien
`MembershipOpsServing`-Vertrag und fokussierten Firebaseadapter; Stores sind mit Speicheradaptern
pruefbar. Android-Rollenfolge und Membershiptransport verwenden `OwnerOperationSession` fuer die
SDK-freie Kontextpruefung. Der Rollenwrite nutzt inzwischen einen gemeinsamen Serverbefehl fuer
Rolle/Kontingente mit atomarer Firestoretransaktion und getrennt bestaetigter Claimsprojektion.
Auth/Firestore sind nicht gemeinsam atomar; Vertrag und verbleibende Rules-/Claims-/SDK-Grenzen:
`managed-user-atomic-write-2026-10-31.md`.

Local profile/owner lifecycle checkpoint (2026-10-31): Android `AppSessionStore` owns an in-memory
identity generation and leases; its refresh caller owns publication of repository read results.
Profile state consumes that generation, preserves same-session drafts and rejects stale completions.
iOS profile/AuthManager results are scoped to their originating session. Owner briefing additionally
requires current permission and a request token. These are client-state protections, not replacements
for backend authorization or evidence of completed SDK/device acceptance. Targeted checks and limits:
`skydown-six-reference-flows-2026-10-31.md`.

Describe UI changes, data/Rules contract, failure/conflict behavior, privacy/cost impact, actual verification and deployment status. Keep unknowns explicit. Source completion, compilation, operator acceptance and live release are distinct milestones.
