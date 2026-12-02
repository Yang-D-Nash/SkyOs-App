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

Isolated Apple sandbox client (2026-11-07, local): `tools/AppleSandboxClient` is an independent
build-only iPhone project, not a product feature/target or production-source dependency. Eleven
focused native modules separate authorization/context and receipt contracts, journal/codec/filesystem
policy, actual Keychain/iOS-protection/StoreKit adapters, orchestration, composition and presentation.
No Firebase/Genkit/packages, HTTP client, customer grants, startup observers or export/reset path.
App composition only wires sealed device adapters; test fakes never enter its target. An explicit
source-allowlisted macOS CLI tests the real policy/state/codec/filesystem layers with synthetic
adapters and temporary SSD files; no real StoreKit, Security or app entrypoint is linked. 86 cases
and three renewed sealed builds pass. No device Keychain, iOS protection, true crash or provider
acceptance claimed. No activation, installation, app execution or deployment.
[Latest test scope and evidence](release/apple-sandbox-client-local-tests-2026-11-07.md).

Apple authenticated-source follow-up (2026-11-07, local): a lazy function-scoped SecretParam
feeds strict app/environment/purpose/P-256 validation and fresh five-minute ES256 tokens.
Only the iOS sync callable declares this secret. The composition root now binds the injected
GET reader; no credentials loaded at initialization or from files/client payloads. Existing
status policy/store remain authoritative; token sign/transport stays outside transactions.
No real credential creation, provider call, deploy or budget change. [Contract and evidence](release/apple-status-auth-source-2026-11-07.md).

Earlier Apple current-status checkpoint (2026-11-06, local): SDK-free payload policy and UID-bound proof
validation separate current status from old client receipts. An injected bounded reader/verifier
orchestrator precedes the existing atomic store; provider IO never enters transactions. The
composition root requires this current path but leaves its authenticated reader deliberately
unbound, so deployment is blocked pending approved credentials/source and provider acceptance.
Prepared fixed-host GET transport uses an injected token port. No Notification handler, scheduler,
provider request, budget increase or live activation. [Contract and evidence](release/apple-current-status-2026-11-06.md).

Stripe period compatibility follow-up (2026-11-06, local): one SDK-free payload adapter validates
legacy subscription periods and modern single-item periods, product/list integrity and version markers.
Checkout retains only the same evidenced purchase period; no guessed expiry or provider fetch.
The existing transactional store consumes the result; duplicate legacy extraction is removed from
the composition root. New event metadata is bounded version/source evidence, not funding or quota.
[Local tests, exact contract and unverified provider/runtime gates](release/stripe-period-adapter-2026-11-06.md).

Payment compatibility follow-up (2026-11-06, local): injected Apple/Stripe reconciliation
stores own atomic profile/canonical/event/admission writes; pure receipt/state policy owns
freshness and bounded input. Merch reconciliation reads current session/amount/currency and
private financial binding inside its transaction. HTTP transport verifies signature before
dispatch; no provider IO in these stores. Roots delegate, native adapters remain unchanged.
Source guards follow the extracted period/proof paths instead of relying on formatting.
[Evidence, prior guard correction and remaining live/provider gates](release/payment-compatibility-2026-11-06.md).

Commerce endpoint preparation (2026-11-06, local): the existing checkout factory accepts a
provider port defaulting to the unchanged Stripe implementation; no public dependency injection
or additional feature logic in the composition root. Actual export expressions are tested without
initializing the live root; memory and demo-Firestore tests share production persistence and scoped
lifecycle boundaries. Explicit 60-second admission timeout changes only the local export options.
The three missing names are not an isolated deployment: verified-store settlement, webhooks and
deletion must retain compatible contracts. No credentials, deployment, native change or budget increase.
[Preparation, evidence and coordinated rollout gates](release/commerce-endpoint-preparation-2026-11-06.md).

Android hygiene/WebView follow-up (2026-11-06, local): explicit imports and focused validation/
receipt helpers retain financial and account boundaries. SDK-free weak identity retirement
feeds the existing native WebView adapters, not a global navigation or player service. Renderer
termination is view-scoped, cannot re-use a destroyed instance and never auto-reloads playback.
Source guard follows the extracted cart session assertion and verifies both commit checkpoints.
No rules disabled, provider SDK changes, cloud writes or iOS runtime modifications.
[Verification and remaining native/release limits](release/local-hygiene-lint-2026-11-06.md).

Owner net review follow-up (2026-11-06, local): paired SDK-free DTO/state stores bind private
RAM state to account generations. Native review/detail leaves consume supplied values and
reuse design components; disabled injected gateways initialize no SDK. Internal backend
context handler, bounded read-only report reader and pure projection delegate pool approval to
the existing atomic contract. No customer top-up, public endpoint or live activation.
[Flow, costs, verification and remaining binding](design/owner-net-review-2026-11-06.md).

Apple pooled allocation follow-up (2026-11-06, local): SDK-free policy/fingerprint validation,
owner approval, fiscal-source claims and injected report/cohort allocation transactions are split
from the AI source guard. Aggregate financing uses `allocatedNetEurMicros`, never invented
customer proceeds. Changed report gates stop subsequent funded admissions in their existing
transaction; no user scan, source reapproval reset, operator subsidy or public export.
Policies and factories remain default-off; authentic report/owner model approval and cloud
acceptance remain separate gates. [Contract and evidence](design/apple-net-allocation-contract-2026-11-06.md).

Store net-source preparation (2026-11-06, local): default-off injected importers split bounded
HTTP/download transport, pure provider money/TSV interpretation, shared API-admission journals
and private report storage. Google verifies subscription/account/order facts before the existing
net-funding recorder; a fresh period comparison prevents late attribution, negative evidence
can freeze only an existing bound balance without inventing zero revenue. Apple financial
aggregates are quarantined, not silently distributed to users. No importer Function export,
scheduler, credential provision, net allocation, operator limit increase or live activation.
[Evidence, primary sources and remaining allocation gate](design/store-net-revenue-preparation-2026-11-06.md).

Revenue-funded AI admission follow-up (2026-11-06, local): injected admission composes the
existing operator text allowance, paid period allowances, private net funding and durable request
identity before the parent's daily/global commit. No provider IO in transactions; the former second
text reservation is removed. Separate pure funding validation and an unexported trusted-import
storage port claim both receipts and unique financial evidence lines, freeze changed evidence and
never refill an existing balance. Operator limits remain unchanged. Real revenue import, retention,
customer migration and live acceptance remain explicit gates, not inferred from a simulated proof.
[Contract and verification](design/ai-funded-pools-atomic-admission-2026-11-06.md).

Paid-AI month/year follow-up (2026-11-06, local): pure period/terms/allocation modules
separate verified funded store terms from the stable account monthly allowance. The injected
allocation store joins both counters, pinned terms, request identity and lifecycle in the existing
authorization transaction. Native Apple proof and opt-in Google order IO feed a minimal canonical
receipt; missing cost proof does not strand financial ACK or reset owner-customized limits.
No price, live flag, customer migration, deployment or model call was activated.
[Contract, evidence, costs and gates](design/paid-ai-monthly-annual-contract-2026-11-06.md).

Play RTDN preparation (2026-11-06, local): default-off Pub/Sub export factory wires injected
intake policy, private account registry, fenced event/API-reservation ledger and verified provider IO.
The native callable and closed-app worker use one strict pure state resolver and one atomic
financial projection/CAS store; neither message type nor an old client response grants new rights.
The composition root delegates instead of duplicating the legacy Google status/writer bodies.
No trigger, IAM permission, topic, provider call, customer change or paid-AI budget opening was
activated. Legacy binding, true cloud acceptance and operational review/redrive remain release gates.
[Contract, local evidence and cost limits](design/google-play-rtdn-preparation-2026-11-06.md).

Pending recovery (2026-11-06, local): paired SDK-free `MembershipRecoveryStore` and models
own state, context leases, event follow-up and a short verified-result cache. The app-owned
Android service holds the shared Play connection; native panels accept supplied state/actions.
iOS receipt collection/finishing stays in a focused StoreKit adapter. A read-only injected
backend module projects only the authenticated account's existing admission; it never releases
a reservation or grants entitlement. Native adapters retain provider IO and context-checked
profile publication. No new scheduler, background guarantee or live activation is implied.
[Evidence, operation/cost contract and release gates](design/pending-membership-recovery-2026-11-06.md).

Annual/native admission (2026-11-06, local): SDK-free period/intent models validate exact
selection and server response; native payment adapters own mandatory reserve/cancel IO, not
entitlements. Injected backend policy/gate/handler modules serialize app-initiated purchases
across providers with the account lifecycle barrier. Index wires them to verified receipts,
Stripe checkout and reviewed deletion; it does not own the admission policy. New-sale pause
is separate from receipt reconciliation. External/legacy purchase and client-reported cancel
limits remain explicit, not a guarantee of globally atomic provider billing.
[Contract, costs, tests and rollout gates](design/annual-subscription-admission-2026-11-06.md).

Catalog/native-membership follow-up (2026-11-06, local): paired SDK-free membership policies
own exact scope admission/status/mapping semantics, never entitlement authority. A focused
Swift sync window coalesces same-context receipts; StoreKit/Firebase adapters retain transport.
Android shares one native membership presentation for Bot/Agent and exact offer selection.
Catalog creation closes on a context-bound explicit acknowledgement, not global busy/error.
New backend account binding is a pure verified-response check, wired before Play acknowledgement;
paused native reconciliation remains distinct from new sales. Annual iOS selection is locally
extended in the follow-up above; legacy compatibility and remaining catalog publication flows
are release gaps, not silently enabled functionality.
[Evidence, migration gate and cost limits](design/catalog-membership-flows-2026-11-06.md).

Store/category follow-up (2026-11-06, local): paired SDK-free configuration codec/mutation
contracts and injected editor stores own loaded snapshots, draft validation and request lifetime.
Focused Firebase adapters alone own the public fixed-path transaction; unrelated iOS payment
saves no longer serialize subscription settings. Native panels accept state/actions. Category
reference summaries are loaded-only orientation, not deletion permission. Soft hide retains
the category; the obsolete native delete route is removed and prepared Rules deny deletion,
validate after-state references and remain undeployed. Swift root ratchet is 5570; Android5880.
[Scope, costs, local tests and rollout limits](design/store-category-parity-2026-11-06.md).

Catalog/account follow-up (2026-11-06, local): paired SDK-free `ManagedAccountEditorInput`
owns editor limit/compatible-plan/revision eligibility only; `CatalogEditorAttempt` and image
checkpoints own local opening/URL identity. Native control/reload leaves receive bindings and
callbacks. Root drafts retain opening revisions and require explicit confirmed adoption of newer
loaded profiles, not silent field/reset/CAS rebinding. Existing services retain real authority.
Root ceilings are tightened to Swift5640/Android5880, not clean-architecture completion.
[Evidence, costs and remaining Store-config/category parity](design/catalog-account-world-2026-11-06.md).

Moderation/support follow-up (2026-11-06, local): paired SDK-free Chatworkspace contexts,
leave requests and frozen moderation decisions own UI identity/draft checks only. Native
report/discard leaves reuse existing rooms, surfaces and transitions. Store/ViewModel retain
revision-bound writes; acknowledged moderation writes are distinct from following list reads.
Support navigation allows unfinished reads to return without reopening their transcript.
No new IO, backend authority or durable draft storage. Actual memory tests and native limits:
[moderation/support world](design/moderation-support-world-2026-11-06.md).

Read-only owner queues (2026-11-06, local): paired SDK-free `OwnerReviewRecord` and
`OwnerReviewWindow` own loaded-only search, status-copy keys and six-record disclosure/page
state. Native `OwnerReviewRecordCard` leaves consume values/callbacks, not IO or permissions.
Existing legacy server readers remain in their original roots with their prior owner/session
and cursor gates; no new persistence, transport or financial authority. Scope, costs and
unaccepted native/SDK boundaries: [admin records world](design/admin-records-world-2026-11-06.md).

Owner fulfillment presentation (2026-11-06, local): paired SDK-free
`FulfillmentJourneyPresentation` and native leaves render exact saved/draft orientation,
never write/transition eligibility. Native roots retain existing stores, context-bound discard,
revision checks and private-cost boundaries. Android feedback is typed in its existing feature
state; the order card accepts a supplied management callback rather than owning permissions or IO.
Shared tokens/workspace headers, shipping-first sections and optional logs are documented in
[owner fulfillment world](design/owner-fulfillment-world-2026-11-06.md). No deployment or native acceptance.

Orders presentation follow-up (2026-11-06, local): paired SDK-free `OrdersPresentationState`
owns six-record viewport, ID-bound disclosure and unique loaded notification focus only.
Native roots retain data/permission ownership and reconcile settled results; detail UI resets
with the existing account lifetime. `OrdersOrderSummary`/`OrdersItemList` render supplied
customer facts. Android's extracted `OrdersOrderCard` accepts a tracking callback instead of
owning platform navigation. Payment/shipping remain separate stored facts; private costs and
financial authority do not enter the new leaves. Memory/source/build evidence, UI-only paging
and native acceptance limits: [orders world](design/orders-world-2026-11-06.md).

Recovery presentation follow-up (2026-11-06, local): paired `CartRecoveryHeader` leaves
consume supplied copy/activity, without actions, observers or status decisions. Native checkout
and original-direct-intent cards keep their existing recovery/confirmation/context ownership;
orders precede optional cleanup. Android activity is separate from authentication/action gating.
No automatic polling, new transport or journal/storage change. Source/build evidence and native
acceptance limits: [recovery presentation](design/recovery-presentation-2026-11-06.md).

Review submission follow-up (2026-11-06, local): paired SDK-free admission contracts
separate ready, submitting and needs-review UI phases using per-review/per-attempt identity.
Roots reserve before dispatch and retain existing account/cart fences; feedback owns no retry,
transport or payment-success decision. iOS compares a generic in-memory opening-source snapshot
before dispatch and freezes visible review values during reservation; Android retains its
existing frozen source. The Android review now stays open while pending. These source/memory
contracts are not a distributed lock or real SDK-cancellation acceptance.
[Actual tests, compilation and native limits](design/review-submission-state-2026-11-06.md).

Checkout review presentation (2026-11-06, local): native review roots compose supplied
values and existing callbacks. Small `CartCheckoutReviewItems` leaves own only a bounded
three-line display window through the existing page controls; no catalog/network/submit
authority. Both expose full variants and the same detail-section order; iOS receives existing
contact/address/payment form values. The native roots retain their different review-source
and submitting lifetimes, not a new cross-platform transaction contract. Source/compilation
evidence and unaccepted gesture/session/payment limits:
[checkout review](design/checkout-review-parity-2026-11-06.md).

Artist/video return presentation (2026-11-05, local): paired SDK-free
`ArtistVideoSelection` retains exact public source focus independently from provider position.
iOS Artist owns its video-presentation binding above both panes; Android retains small source
values with a context-keyed saver. Full settled catalogs reconcile focus, never filtered or
loading/error subsets. Native scene headings and explicit origin-return chrome own no player
or IO; existing bounded capture and account/lease checkpoints remain authoritative.
[Memory/source/build evidence and native limits](design/artist-video-return-scene-2026-11-05.md).
Related-version follow-up: a separate SDK-free window owns three-clip pages, reveal and
source-list bounds. Artist-scoped iOS bindings and a two-value Compose saver retain only UI
state; native navigation leaves dispatch no player/provider action. No extra catalog IO.
[Shared vectors, actual binding/saver evidence and limits](design/related-video-window-2026-11-05.md).

Saved direct-order recovery UI checkpoint (2026-11-05, local): Cart owners orchestrate
account-bound recovery state, existing protected journals remain adapter-owned. Small native
cards present saved intent and explicit confirmation, not transport or price authority.
Paired SDK-free admission policies reject stale epochs/requests/owners and blocked actions;
iOS saved-selection parsing is separately testable. Recovery adapters resend the identical
saved payload/ID only on confirmation, correlate receipts before Cart completion and reuse
existing callable plumbing. Ordinary new starts recheck the local journal and cannot bypass
known pending state. [Memory/build/source evidence and remaining native/rollout limits](design/direct-order-recovery-ui-2026-11-05.md).

Direct-order completion checkpoint (2026-11-05, local): native journals remain in protected
device adapters. Order adapters expose acknowledgement only for the deterministic order ID of
the currently saved owner/request. Feature owners persist cart completion before calling that
acknowledgement; failed persistence or mismatched receipt cannot release another request.
Confirmed account deletion invokes scoped native journal removal, and the existing server
deletion-marker transaction now includes direct-request references without deleting order or
financial history. Memory tests and native compilation are not OS-storage/crash or Firestore
transaction acceptance. Migration of older clients and a full saved-intent recovery UI remain
separate at that earlier checkpoint; the local saved-intent recovery UI is now implemented
as documented above. Native/SDK acceptance and migration remain open. No deployment or installation is implied.

Cart/checkout-return checkpoint (2026-11-04, local): `CheckoutResumeRecordStore` owns the iOS
device-record adapter and generation/write fences; the observable ResumeStore owns workflow
state and server reconciliation. The synchronous Auth epoch keys a single native form tree and
guards async effects and reentrant load publication. Android `CheckoutRecoveryCommit` owns only
persist → finishPending → publish ordering through injected callbacks, never cross-file ACID or
payment authority. Actual AppCartStore recovery ports freeze the owner/snapshot and carry App
epoch, Cart lease and cancellation guards. `CheckoutReturnContext` is correlation before server
read, not authentication. Explicit check/resume/restore/discard/close/order routes consume owner
state; the native review leaves do not submit orders themselves. SDK-free review policy compares
Android draft/config/selection sources before starting. iOS ConfirmSheet is now a focused leaf
under its own budget instead of expanding the legacy Cart root. [Memory evidence, UI/adapter
limits and remaining direct-order idempotency risk](design/skydown-cart-checkout-return-2026-11-04.md).

Shop product-selection checkpoint (2026-11-04, local): paired SDK-free `MerchProductOptions`
derives catalog options, canonical retained labels, preview variants, bounded image sources and
displayed/current purchase-source equality. Existing feature owners retain IO and visibility;
presentation cannot authorize price/payment. iOS `ShopProductDetailDestination` borrows the
current catalog owner, while Android resolves selected identity from the unique currently visible
row. Missing/ambiguous identity renders an explicit return state, never an opening-snapshot price.
Callbacks carry immutable session epochs before mutation and after results. KMP resolver now
rejects globally blank/duplicate variant IDs as iOS already did. Native cart policies reject old
line-price/currency merges and nonfinite prospective totals, without repricing stored carts or
changing server authority. No new observer/SDK; existing purchase persistence and Skydown
presentation components remain. [Approved memory tests, compilation and native limits](design/skydown-shop-product-selection-2026-11-04.md).

Artist catalog workspace checkpoint (2026-11-04, local): SDK-free paired
`ArtistCatalogWorkspaceState` owns pane/window/context rules, not media authority. SwiftUI
retains its video-presentation DTO above the selected pane; Compose uses a context-keyed
`SaveableStateHolder`. Only the selected UI subtree mounts. Existing track/video owners
remain above selection and own IO; the iOS tracks owner records actual settled lookup identity
instead of letting pre-task emptiness look like a completed catalog. Focus/source policies
resolve actual uniquely loaded work before media effects. Stable page plus login epoch fences
actions, and iOS child video presentation checks the epoch before both callback and modal
assignment. No display-copy URL is promoted to an actual provider source. The default main
Music composition and infrastructure ownership remain unchanged. Production-state tests,
native compilation and source checks are separate from real gestures/player/accessibility
acceptance. [Scope and evidence](design/skydown-artist-catalog-workspace-2026-11-04.md).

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

Media-discovery checkpoint (04.11.2026, local): paired `VideoCategoryChoice` and
`VideoCatalogSummary` consume existing values/callbacks, not transport or playback.
The focused song stage delegates to the established activity policy/indicator;
`StudioServiceRow` renders supplied package copy and explicit expansion. A retained
missing filter stays inspectable; native UI callbacks only reveal the existing result
list. Artist hero navigation is an explicit native action with a scoped scroll target,
not a photo-wide hidden hit area or new media command. Compilation/source evidence,
costs, remaining inner-catalog composition and native acceptance limits:
[media discovery](design/skydown-media-discovery-direction-2026-11-04.md).

Self-explanatory-world checkpoint (04.11.2026, local): paired `SkydownWorldIdentity`
leaves add native orientation symbols and the existing finite editorial Horizon cue,
not feature state or a new renderer service. Workspaces retain static orientation.
`HomeDestinationButton` consumes labels/actions; responsive layout does not change
navigation ownership. Admin displayTitle/localized copy are separate from immutable
raw route identities. Static launch colors use ordinary platform resources. Optional
intro interruption publishes an attempt-bound signal; the actual owner retains playback
permission and the UI returns to arrival rather than auto-resuming. No new transport,
dependency, paid activation or Rive release widening. Screen coverage, compilation,
remaining Detekt findings and native/runtime limits:
[screen direction](design/skydown-screen-direction-2026-11-04.md).

Background/focus follow-up (04.11.2026, local): native media have explicit foreground
admission, not a resume command. Foundation `MediaForegroundLifecycle` combines
scene/native application signals through a separate UIKit source adapter; app roots
only wire it. Android immediate RESUMED/ON_PAUSE observers avoid UI-state coalescence.
Actual transport listeners retain source/attempt/closed fences and capture-before-pause;
AVKit activity is adopted through the existing native owner, including pending restore.
Home and explicit artist/fullscreen/Agent media reuse that owner; account-bound Agent
state cannot rebind old results. Intro owns a focused one-shot policy for its local
bundle, not an HTTP-only video path. Muted ambient paths remain separate. Existing
250-line native-manager budget is unchanged. Memory/build evidence, costs, one-shot
and actual OS/device/multiwindow limits:
[media-background-focus](design/skydown-media-background-focus-2026-11-04.md).

Native Android takeover follow-up (04.11.2026, local): inline/reel/direct-original
scopes now inject exact account/work/source and capture ports into a bounded
`NativeVideoMediaOwnershipLifecycle`/actual Media3 listener. It owns only scoped
arbiter registration, capture-before-pause and lifecycle visibility, never a player,
source load, seek or play command. Keyed callback cells prevent disposal retargeting;
roots retain account revocation/final transport cleanup and capture before checkpoint
lease handoff. The global factory and silent decoration are unchanged. Actual listener/
session memory tests, iOS reference regressions, compilation and device/browser limits:
[native-media-takeover](design/skydown-native-media-takeover-2026-11-04.md).
No new Firebase position storage, service or dependency.

YouTube-lifecycle follow-up (04.11.2026, local): matching SDK-free Activity policies
separate playback edges from timer samples and bind native pause acknowledgement
to the exact request. The shared wrapper independently fences provider pause latency,
foreign-source returns and duplicate Ready. WK navigation now owns actual navigation/
generation fences in a dedicated adapter; loading reports retain account/lease context.
Android's small scoped arbiter covers YouTube and music previews, not a new global
factory policy or every native video scope. Existing 250-line coordinator ceiling
is unchanged. Evidence and explicit device/cross-player limits:
[youtube-media-lifecycle](design/skydown-youtube-media-lifecycle-2026-11-04.md).
No new provider API, durable history, backend operation or dependency.

YouTube-resume checkpoint (04.11.2026, local): SDK-free bounded contracts keep provider
IDs, account lifetimes, lease/sequence and actual playing evidence separate from UI
labels/tracking links. One shared HTML/JS wrapper uses official IFrame cue/time APIs;
native copies and built bundle/asset-merge bytes match. Dedicated WK/WebView adapters
own origin/frame/token checks, bounded close and browser handoff; generic non-YouTube
surfaces gain no bridge. Provider-related clips remain playable but cannot write the
configured clip's time. App roots inject only scoped RAM state; no Firebase position
persistence or new backend authority. Evidence, dependency, costs and native limits:
[youtube-resume](design/skydown-youtube-resume-2026-11-04.md).

Song/video position checkpoint (04.11.2026, local): preview owners distinguish cached
paused/failed position from a transient adapter value; required readonly retains
ports authorize reuse of an owned exact-source item, not server access. Swift native
video IO is extracted to Services/Music/VideoPlaybackManager; catalog inline/reel/
original views borrow that current owner. SDK-free NativeVideoPlaybackPolicy owns
intent tickets and pending seek targets. Android NativeVideoPlaybackCheckpoint and
NativeVideoPlaybackSession own one account/source-bound checkpoint through injected
readonly position inspection; native lifecycle/focus listeners stay in the three
touched presentation scopes, not a new global factory policy. SongVideoHandoff leaves
validate current work/source and fresh clip relations before navigation pauses media.
Actual-controller/adapter memory proofs, build results, costs and provider/device limits:
[song-video-handoff](design/skydown-song-video-handoff-2026-11-04.md).
No durable bookmarks, cross-media timestamp translation or new Cloud operations.

Media-return checkpoint (04.11.2026, local): SDK-free `ArtistMediaHandoff` contracts
bind a factual video credit to one actual page ID and one tap. Native presentation
owners retain the source browser and account/attempt fences; Swift separately owns
pending asynchronous dismissal. `ArtistMediaPreviewGate` grants only the explicit
artist presentation, without broadening root playback visibility. Value-only public
`ArtistVideoCatalogSnapshot` input returns before constructing default video IO;
retry remains owned by the source browser. New native leaves reuse existing editor
leave guards and design components. Shared transition fixtures, actual session tests,
build evidence and native/rollout/cost boundaries:
[media-return-paths](design/skydown-media-return-paths-2026-11-04.md).
No second video observer or new backend service is introduced for this route.

Global video alias search checkpoint (04.11.2026, local): immutable SDK-free indexes
expand only uniquely attributed credits; raw factual search remains distinct from
artist filtering. Stable page IDs and raw fallback labels are separate local UI state,
not parsed presentation IDs or new Cloud fields. Shared Swift/JVM vectors, deferred
Swift editor snapshots and rollout/cost boundaries:
[global-video-alias-search](design/skydown-global-video-alias-search-2026-11-04.md).
No new backend search/listener or deployment.

Artist rename/media checkpoint (04.11.2026, local): existing source IDs/slugs stay
stable; bounded append-only public credit history is distinct from account/role and
provider authority. SDK-free native identity/resolution policies feed current artist
labels, retained provider lookups and unique media matching. CAS writers serialize
the loaded raw history, not arbitrary UI values; local Rules retain the prefix and
block assigned-editor identity changes. Build/memory/emulator evidence, rollout order
and remaining global search/native/old-data limits are in
[artist-rename-links](design/skydown-artist-rename-links-2026-11-04.md). Not deployed.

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
