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

## Remaining architecture work

- KI-Verlauf trennt SDK-freie Lese-/Wartungsverträge, gemeinsamen Firestore-Codec, rein lesenden Cursor-Adapter, account-/auswahlgebundenes Window und gemeinsame Ladeaktionen für Bot/Agent. Präsentation merged Teilseiten und darf kein vollständiges Replace oder Pruning auslösen. Vollständige Bereinigung bleibt im Wartungsadapter, parallele/wiederholte Scans sind lokal für 15 Minuten zusammengefasst. `check_ai_boundaries.mjs` prüft diese gezielten Grenzen samt Source-/Zeit-/Session-Indexes. Kein globaler Kosten-/Aufbewahrungsnachweis; Indexrollout, Mehrgeräte-/Löschkonflikte und Android-Parität offen. Siehe ai-history-window-2026-10-17.md.

- Checkout-Wiederaufnahme trennt versionierte Auswahl/Verträge, Keychain-Persistenz, serverlesende Zahlungsprüfung, separaten Request-Recovery-Transport und accountgebundenen Resume-Store. CartView komponiert die Status-/Recoverykarte, CartViewModel delegiert Persistenz/Reconciliation. Backend-Start/Recovery, atomare Bestell-/Finanz-/Bestands-Persistenz, terminaler V2-Anfrageabschluss und SDK-freie Request-Policy sind fokussierte Module; der Einstieg verdrahtet nur. Der Abschluss setzt einen Marker unter derselben Request-ID, statt Bestellungen zu stornieren oder aus einem leeren Lookup auf Nichtzahlung zu schließen. `check_reliability_boundaries.mjs` bewacht gezielte Grenzen, V2-Start-/Abschlussvertrag, Provider-Wiederholungsvertrag und KI-Accumulator-Lebensdauer. Keine neue Zahlungsautorität im Client; funktionale Sicherheits-/Providerabnahme und Android-Parität bleiben offen. Siehe core-reliability-2026-10-17.md und checkout-request-recovery-2026-10-17.md.

- Nutzerchat besitzt eigene SDK-freie Verträge, accountgebundene iOS-Services/Stores und native Präsentation; separate Backendmodule für Nachrichten, reportbegrenzte Owner-Moderation und operationsgebundene Löschbereinigung. `check_chat_boundaries.mjs` prüft gezielte Schichtgrenzen und standardmäßig geschlossene Freischaltung. Keine allgemeine Owner-Nachrichtenlesefunktion. Android, Push/Ungelesen, Support-/Aufbewahrungsentscheidung und funktionale Sicherheitsabnahme bleiben offen; siehe direct-chat-2026-10-17.md. Keine Liveaktivierung.

- Manual order listing uses an injected `ManualMerchOrderListing` contract. Manual fulfillment uses an injected `ManualMerchFulfillmentRepository` for server reads, revision-checked saves, history and notification records. Their Firebase implementations live under Services/Order; records under Models/Order have no database SDK dependency. Stores retain account/session orchestration, not query construction or snapshot mapping.
- Catalog mutations use injected `MerchCatalogWriting`: category/reordering/archive operations in `MerchCatalogWriter.swift`, product serialization and atomic public/private writes in `MerchProductWriter.swift`. Realtime listeners/mapping use injected `MerchCatalogReading` in `MerchCatalogReader.swift`, with SDK-free events/private-cost records. Store validation still runs before writes. Auth changes invalidate the store permanently, cancel observation, clear data and close editor/export drafts; queued responses are checked against the bound account. Cache/pending snapshots do not authorize editing. Local document fingerprints (`MerchCatalogVersion`) compare the full loaded product and private-cost document inside the save transaction; category save/delete and product archive also compare their loaded document. Tokens are not persisted. Visible-product save reads its category within the transaction. Rules remain the authority; preventing category deletion concurrent with a new product assignment still requires a server-owned reference protocol and remains open.
- Existing stores/adapters remain under Views/Shop to avoid a mass move while consolidating. Relocate them into feature state/Services only with reference/build review.
- Large Settings/Music/Video surfaces and Functions entry point still need gradual decomposition.
- Settings now has seven value/binding/callback-based presentation modules guarded by `check_settings_boundaries.mjs` in hygiene CI. The remaining ~6,800-line root still contains legacy orchestration; its line ceiling is a migration ratchet, not proof of architectural completion.
- Android catalog/fulfillment CRUD parity, refunds, private receipts and true cost reconciliation are not solved by folder structure.
- Android manual fulfillment now has SDK-free records/contract, a Firebase repository, account-bound ViewModel and Compose dialog with a dedicated ViewModelStore. Full Android catalog CRUD parity remains open. `check_android_fulfillment_boundaries.mjs` enforces these targeted layer/size boundaries; no runtime/security proof is implied.
- Secret scanning, dependency automation, branch protection and aggregate spending limits need their own verified configuration; no such external account changes were made here.

## Required feature handoff

Describe UI changes, data/Rules contract, failure/conflict behavior, privacy/cost impact, actual verification and deployment status. Keep unknowns explicit. Source completion, compilation, operator acceptance and live release are distinct milestones.
