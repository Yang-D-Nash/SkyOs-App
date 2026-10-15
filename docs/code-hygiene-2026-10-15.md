# Shop modularity and CI guardrails

## Refactoring

### Research-led brand interaction: first Home implementation

Researched official Apple HIG materials/disclosure/picker/accessibility guidance, SwiftUI scroll
alignment, Android Compose carousel patterns and Figma prototyping. Product-specific recommendations,
source links, per-surface component matrix and remaining roadmap are recorded in
brand-interaction-research-2026-10-15.md. No speculative 2027 framework or paid dependency introduced.

Extracted HomeServicesOverview from the utility-row file into a dedicated component. Added branded
chapter hierarchy with persistent benefit previews, one expanded detail section and real project/shop
actions, using existing typography/colors and localized DE/EN copy. Added native snapping Music/Video
cards with direct selection buttons and large-accessibility-text linear fallback. Selection changes
stop the other native player; inactive embedded video is removed. Reduce Motion is respected.

Figma plugin availability/account confirmed; no Figma design created or modified, no subscription
upgrade. The connection reports a View seat; concrete file edit access remains to be established.
Plugin-management skill guided discovery/connection verification only, not a claim of a Figma deliverable.

iOS generic-device Debug build succeeded in
`/tmp/skyos-iphone-20261015.QGZGEM/home-design-research-final-build.log`; DE/EN string files pass plutil
and diff whitespace checks pass. No functional tests, simulator/app launch, visual screenshot review,
device installation, Android changes, Backend deployment or Store release in this package. Home and
other surfaces are not claimed fully redesigned or visually accepted.

### Targeted live shop Rules unblock

After fresh Firebase CLI login, read the active Firestore release and confirmed it still referenced
the 2026-08-06 ruleset, missing merchCategories/merchandiseCosts/orderFinancials. With explicit owner
deployment authorization, backed up the live source and inserted only those three collection matches.
The Rules API accepted the new source; release activation and subsequent full-source readback confirmed
exact equality. No full local Rules deployment, Storage/Functions/provider changes or data writes.
Details, exact source snapshots, IDs, hash and rollback constraints live in
`ops/firebase/2026-10-15-shop-rules/README.md`. No functional tests. Operator must reopen and accept
the shop flow. This is a narrow live compatibility rollout, not the full backend modernization release.

### Device feedback: shop read failures and YouTube app identity

Shop listener errors now retain their source and render inline with collection labels and retry,
instead of the same generic permission popup for all four streams. Permission text distinguishes
server authorization from local installation; editing still fails closed without complete private
cost/catalog data. Financial read failure no longer disables section navigation. Live Rules read
attempt returned HTTP 401 (expired CLI access); live permission diagnosis and correction remain open.

YouTube WKWebView now identifies the real bundle ID in Referer rather than spoofing youtube.com as
Referer/Origin, following Google's embedded-client identity documentation. Extracted shared surface
from VideoHubView, added request identity tracking, teardown, navigation/process-error callback and
explicit user-play requirement. Dedicated YouTube sheet adds reload and fallback guidance outside
the player. No claim that restricted/private/age-gated videos can be forced to play. See
shop-permissions-youtube-2026-10-15.md for source attribution and diagnostic limits.

iOS device Debug build and signature verification succeeded; all three static guards and whitespace
checks passed. No functional tests, auto playback, cloud writes or deployment. Device installation
initially failed with CoreDeviceError 3002 / remote connection failure; outcome of retry recorded below.

Retry succeeded: devicectl confirmed `App installed` for com.skydown.ios on Yang D. Nash's target
iPhone. No automatic launch or playback. Shop live permissions remain unresolved, not claimed fixed.

### Installation package: Android manual fulfillment and account-bound order state

Added separate Android fulfillment records/contract, Firebase repository, ViewModel and full-screen
Compose dialog. Entry is visible only to owner sessions for confirmed manual orders; backend remains
the authority for refund/cancel/transition/reference validation. Server reads load revision/history
and private notification status. Saves require the expected next revision. Exact BigDecimal-to-minor
conversion rejects invalid precision and preserves unknown versus zero. Local status/reference/
tracking/currency validation reduces avoidable failed saves; unknown write outcomes disable editing
until server reload. History/notification failures do not relabel a successful save as failed.

The dialog owns its ViewModelStore and clears it when removed. Account/role changes invalidate and
clear private state; async responses recheck context. Unsaved edits require discard confirmation.
No automatic supplier request, payment, mail resend or refund is added. Backend deployment is still
required and full Android product/category/variant/photo CRUD parity remains open. German owner text
is currently inline; localization and runtime accessibility acceptance remain outstanding.

Android order state now observes user/role context, clears old lists and rejects old query/load
responses on UID/generation/role mismatch. Explicit reload is server-only. New static boundaries
guard model/UI/ViewModel/repository responsibilities. iOS gets disabled editor fields before server
load, explicit backend prerequisites and an accessible catalog-add button label.

Verification: iOS device Debug build succeeded in `installation-device-build.log`; codesign strict
verification passed. Android compilation succeeded in `installation-android-handoff.log`. Logs are
under `/tmp/skyos-iphone-20261015.QGZGEM/`. All three static guard scripts, JS syntax and diff whitespace
checks passed. No functional tests or real provider actions.

Installation: devicectl confirmed `App installed` for `com.skydown.ios` on Yang D. Nash's device
`00008140-000A05163E98801C`; subsequent app listing confirms version 1.0.5 / build 10053. No uninstall,
data reset, automatic launch, cloud deployment or App Store submission. This is an installed interim
build, not completed overall modernization. See installation-workplan-2026-10-15.md for remaining work.

### Default native text through authorized server streaming

Replaced direct Firebase AI Logic text generation in the iOS/Android default facades with their existing server streaming adapters. Removed direct model construction, synthetic direct-route metadata and unused client prompt helpers. Default dependency wiring remains unchanged; there is no direct-provider fallback. Existing server entitlements, quota authorization and estimated owner reservation now apply to this source path. Normal-user access behavior changes to the backend's existing plan restrictions; no entitlement exception was added.

Added `scripts/check_ai_boundaries.mjs` and static CI wiring against reintroducing direct-provider bypasses in those facades. See ai-server-routing-2026-10-15.md for release/configuration limitations: accurate EUR estimates, model/fallback costs and old-client direct access remain unresolved; no universal 15 EUR invoice cap is claimed.

iOS generic-device Debug build succeeded (`/tmp/skyos-iphone-20261015.QGZGEM/ai-server-routing-ios.log`) and Android Kotlin compilation succeeded (`/tmp/skyos-iphone-20261015.QGZGEM/ai-server-routing-android.log`). Static AI/shop guards and diff whitespace checks passed. No tests, paid AI calls, cloud configuration, installation or deployment.

### Own-catalog variant resolution

Extracted checkout variant selection from the Functions composition root into injected `functions/src/payments/catalog-variant.js`. Missing/duplicate stored IDs, unavailable variants, stale IDs and supplied ID/option disagreement fail closed. Shopify variant references no longer select a new-order variant; existing import retirement already blocks legacy products. Compatibility option matching remains only when unambiguous. No payment or production request is triggered by this module.

iOS no longer invents a UUID when reading a variant with no stored ID. Selection refuses malformed identities, excludes unavailable/identity-less options, and publication readiness flags missing/duplicate IDs. Android's existing mapper already preserves absent IDs as empty; backend validation is shared by both clients, but Android UX parity remains open. Added static syntax coverage and manual operator scenarios. No automated tests or live deployment.

Final generic-device iOS Debug build succeeded (`/tmp/skyos-iphone-20261015.QGZGEM/catalog-variant-final-build.log`). JavaScript syntax, static boundaries and diff whitespace checks passed. These do not demonstrate runtime checkout correctness; backend changes remain inactive until separately deployed.

### Optimistic catalog document concurrency

Admin snapshots now attach local SHA-256 document fingerprints to products, private costs and categories. `MerchCatalogVersion` canonicalizes supported Firestore values; unknown formats fail closed. Product saves read both documents in the transaction and compare against the editor's loaded versions before writing. This covers price/text/image/cost edits beyond the existing inventory checks. Private costs appearing after editor load also abort. New product-ID collisions abort instead of merging. Duplication clears original identity tokens.

Category save/delete and product archive/restore now compare the loaded document in a transaction. New categories cannot overwrite an existing document with no loaded token. Visible-product saves read the assigned category in the same transaction and reject missing/hidden categories. No schema migration, persisted revision counter, public cost token or new Rules privilege is introduced; local tokens are excluded from model encoding.

This is optimistic client workflow protection, not a replacement for Rules or a complete category-reference lock: a category can still be deleted after a product assignment commits. Server-owned reference management and Android parity remain open. Operator conflict scenarios were added to manual-release-acceptance.md; no functional tests were run.

Final generic-device iOS Debug compilation succeeded: `/tmp/skyos-iphone-20261015.QGZGEM/catalog-conflict-handoff-build.log`. Static boundary and diff whitespace checks pass. No installation, cloud writes/deployment or store publication.

### Account-bound realtime catalog reader

Realtime product/category/private-cost/financial subscriptions and Firestore mapping now live in injected `MerchCatalogReading` (`Services/Merchandise/MerchCatalogReader.swift`). SDK-independent events, cost records and financial summaries live in `Models/MerchCatalogEvent.swift`. Cancellation removes all four Firebase listeners. The admin store contains no Firestore SDK imports or snapshots.

The store binds to the opening UID. Account change or logout permanently invalidates it, cancels observation and clears catalog/cost/financial state; event consumption and mutation entry/return check the session. The view closes editor drafts, pending delete/archive dialogs and export state on invalidation. Already dispatched writes cannot be undone by client invalidation; server Rules remain authoritative.

Only server-confirmed, non-pending snapshots mark data ready. Cached/pending events revoke readiness; product editing and category deletion cannot proceed before product/category/private-cost data is complete. Read failures clear affected data. Public legacy cost fields are never a fallback for missing private costs. The UI explains paused editing and leaves the close action available. This prevents initial partial loading from opening an editor with unknown costs that could later overwrite known values.

Generic-device iOS Debug compilation succeeded (`/tmp/skyos-iphone-20261015.QGZGEM/catalog-session-build.log`); static boundary and whitespace checks pass. No functional tests, live reads/writes, installation, Rules deployment or store release. Runtime account-switch/offline acceptance remains for the operator. Category-delete concurrency, all-field product revisions, Android parity and accounting are still separate open work.

### Injectable catalog writes

`MerchCatalogAdminStore` delegates all persistence mutations through `MerchCatalogWriting`. Category, reorder and archive transport live in `MerchCatalogWriter.swift`; product serialization and the atomic merchandise/merchandiseCosts transaction live in `MerchProductWriter.swift`. Validation remains in the store. Existing stock, inventory and archive conflict checks, private-cost separation, null/deletion semantics and manual fulfillment configuration are preserved. No collections or live records were deleted by this refactor.

The targeted guard now rejects direct write/transaction calls in the catalog store and limits both adapter files to 250 lines. Realtime observation and financial/cost mapping still reside in the store; read-side repository extraction, account-bound listener lifecycle and category deletion concurrency remain separate work, not solved by this split.

Generic-device iOS Debug build succeeded: `/tmp/skyos-iphone-20261015.QGZGEM/catalog-writer-build.log`. Static boundaries and whitespace checks pass. No functional tests, Android changes, cloud/Rules changes, installation or deployment.

### Injectable manual fulfillment repository

Moved fulfillment reads, callable saves, history mapping and notification reads into an injectable Services/Order repository with SDK-independent records under Models/Order. The editor store retains session invalidation, cost text validation and presentation state; no Firestore or Functions import remains there. Unknown costs remain nullable. Save responses must confirm the next expected revision; ambiguous failures require reloading. The saved edit snapshot now captures the submitted values, not potentially newer edits made while awaiting the server.

Static boundaries and whitespace checks pass. Generic-device iOS Debug compilation succeeded (`/tmp/skyos-iphone-20261015.QGZGEM/fulfillment-repository-build.log`). No functional tests, installation or deployment. Backend authorization and data contracts are unchanged; manual PODpartner ordering remains manual. Catalog repository extraction, Android admin parity and accounting acceptance remain open.

### Injectable order listing repository

Added `ManualMerchOrderListing` and `FirebaseManualMerchOrderRepository` in Services/Order. Server-only Firestore queries and raw document mapping are no longer in ManualMerchOrdersStore. SDK-free entry/page/cursor models live in Models/Order; pagination uses timestamp seconds/nanoseconds plus document ID rather than passing Firestore snapshots through the feature state. Missing/invalid page cursor timestamps surface an explicit data-quality error.

Store accepts an injected repository, keeps account-generation guards and deduplication, and retains already loaded rows after next-page failure. Static guard now rejects database SDK types in this store and SDK imports in page models, with a 250-line budget for the repository. Default concrete repository construction happens inside the main-actor store initializer, not in a nonisolated default argument. No database request or functional test was executed by the agent for this refactoring.

Verification for this follow-up: iOS Debug generic-device build succeeded (`/tmp/skyos-iphone-20261015.QGZGEM/order-repository-build-final.log`), static boundary guard and whitespace checks passed. No installation or cloud deployment. Android sources unchanged in this step.

### Legacy order UI call chains removed

Removed obsolete payment/completion/delete callbacks from both native order card interfaces and their call sites, iOS delete confirmation state/dialog, native ViewModel mutation methods and payment-progress UI state. The newer fulfillment workflow is now the iOS navigation route; Android still lacks editing parity. Repository compatibility methods remain explicit failures where required by existing shared interfaces, not live writes. Static guard prevents the deleted card callback names/dialog state from returning. No functional test/build; no provider endpoint deletion or change to offline payment acceptance is implied.

### Fulfillment editor separated from infrastructure

`ManualMerchFulfillmentStore` now owns editable state, loading, minor-unit validation and callable orchestration; the SwiftUI editor has no Firebase dependencies. The store is bound to its initial account and permanently invalidates when an auth event changes account, clears private editable references/costs, refuses subsequent writes/loads and ignores late responses. A session change requires a new editor instance. Removing the view releases the auth listener. UI asks confirmation before a manual reload discards edits. Static guard moves Firestore/callable permission to the new store and denies callable access from the other shop components. Fourteen native shop modules are now covered. No compiled or runtime verification performed.

### Order listing separated from view

`ManualMerchOrdersStore` owns loaded entries, search, server pagination, loading/errors and account context. `ManualMerchOrdersView` now depends on the observable store rather than Firebase imports/direct reads. Auth listener clears loaded addresses/names, cursor and search on account change; request-generation checks discard stale responses, including a switch away and back to the same UID. Queued old auth callbacks are ignored if not current. Listener removed on deallocation. New store added to the static size/boundary guard; Firestore access removed from the view allowlist. Fulfillment editor still needs its own repository/store extraction. No build, auth simulation or functional test executed.

### Own variant identity through checkout

Cart models now carry `catalogVariantId`, assigned from the selected native catalog variant. Both native direct-order and hosted-checkout serializers submit it. Cart insertion only merges matching product/options plus variant identity. The backend normalizes and resolves the explicit catalog ID before legacy option matching, rejecting missing or unavailable selections. Existing clients without the new field retain the old fallback resolution; no claim that every legacy field is removed.

Backend rejects source/product-/variant-marked Shopify imports before catalog normalization proceeds. This protects stale carts after deployment, unlike client-only hiding. Native cart provider resolution no longer infers POD mode from a Shopify variant ID; invalid mode remains invalid rather than silently becoming manual. Historical IDs remain readable and no live data migration/deployment was performed. Static checks only; cart identity changes require operator verification before release.

### Completed follow-up: active Shopify settings dependency removal

- Removed Shopify section/cases from both native settings workspaces, including the residual iOS system-check collection refresh.
- Removed Swift state/draft synchronization, collection selection/save helpers and obsolete collection UI component.
- Removed Android ViewModel configuration listener, state fields, cache, save/refresh functions, UI draft effects and AppContainer registrations.
- Repository-wide source-reference searches found no remaining consumers for the six obsolete provider clients/settings files; deleted them (recoverable in Git): two public catalog adapters, two settings repositories/stores and two sync clients/services.
- Updated DE/EN owner-console text and role descriptions to own-catalog terminology. Other locale translations/resource cleanup remains open.
- Static CI guard now requires deleted provider files to stay absent and active native settings/container files to remain free of Shopify references. Historic order/catalog schema fields are deliberately outside this rule.
- This does not remove backend GraphQL/import helpers, compatibility callable names, production cloud functions/secrets or historical schema fields. No live data deletion, secret rotation or deployment.

Earlier notes below describe the intermediate refactoring sequence; the six compatibility/client files mentioned there have now been removed, not merely disabled.

Follow-up: manual fulfillment orchestration moved out of `functions/index.js` into `manual-fulfillment-handler.js`, with injected Firestore, server clock, authorization, runtime config and callable error type. Input normalization/transition rules remain in a separate pure module. The entry point now only wires the callable. Static guard adds a 250-line budget and prevents global Admin SDK imports in those two modules. Removed the unused retired public Shopify catalog registration from Android AppContainer; compatibility classes and remaining legacy settings are not claimed removed. Static boundaries and diff whitespace checks pass; no build or test executed.

The previous 1,575-line `MerchCatalogAdminView.swift` is split into twelve focused files: catalog store, navigation/list composition, order listing, fulfillment editor, CSV document, financial views, shared rows/images, category editor, product editor, publication rules, photo upload adapter and formatting helpers. Cross-file types are module-internal, not public. Imports are restricted to the dependencies each file uses. Xcode uses a filesystem-synchronized source group; no manual file-reference duplication was added.

This is structural separation, not a claim of finished clean architecture. Order views still contain their data access and must later be separated into repositories/view models. Product editing remains comparatively large. Global formatting extensions should eventually move to namespaced value types. The monolithic Functions entry point and legacy Shopify configuration/helpers remain further cleanup work.

## Static guard

`node scripts/check_shop_boundaries.mjs` enforces a 450-line budget for the twelve modules, confines direct Storage/Firestore access to designated adapters, and prevents the two retired public Shopify catalog adapters from regaining known network/configuration calls. This targeted textual guard is not a Swift parser, whole-repository complexity limit, secret scanner or functional/security test. Intentional boundary changes require reviewed guard changes.

Added `code-hygiene.yml`: read-only contents permission, Node 22, five-minute timeout, cancellation of obsolete same-ref runs, no cloud credentials, no deployment. Existing CI receives explicit read permissions and 30-minute per-job timeouts. Existing test jobs are preserved, not executed locally; future eligible pushes/PRs can still run those jobs. No GitHub branch protection or spending cap changed remotely.

## Verification and release limit

Static guard and `git diff --check` completed successfully. No tests, app builds, CI runs, installation, push or deployment performed in this step. New Swift file compilation and functional behavior are not verified. A local script success is not evidence of working CI on GitHub.

Timeouts constrain a run, not aggregate billing. Account spending caps, required checks, branch protections, dependency-update policy and a protected manual deployment process still require repository/account configuration and review. KI/Firebase application cost controls remain distinct from CI budgets.
