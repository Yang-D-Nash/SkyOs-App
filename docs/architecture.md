# SKYDOWN · Architektur

For day-to-day dependency direction, feature ownership, static enforcement and the main-only branch
policy, see [module-boundaries.md](module-boundaries.md). Repository execution rules live in `AGENTS.md`.

SKYDOWN is a native mobile product system with Firebase as the operational backbone. It is built to
keep user experience fast and expressive while moving authority for sensitive behavior into backend
services, rules, and owner-governed runtime controls.

The native clients remain SwiftUI and Compose with focused feature state, SDK adapters and
selected shared contracts. The current [platform matrix](skydown-platform-sync.md) tracks
source alignment and available evidence. Store versions and deployed server configuration
must be verified separately. The [5 November hygiene report](preupdate-hygiene-2026-11-05.md)
is a historical checkpoint.
The November 1 report remains historical. The latest order-flow evidence is documented in
[order-flow-final-local-2026-11-05.md](design/order-flow-final-local-2026-11-05.md).
The [2026-10-15 consolidation](consolidation-2026-10-15.md) remains historical evidence, not the
latest release status.

## 1. System Overview

SKYDOWN consists of:

- an iOS app built with SwiftUI
- an Android app built with Jetpack Compose
- a Kotlin Multiplatform shared module for shared models and domain helpers
- a static website in `site/` for public portfolio, production packages, app distribution and support
- Firebase Auth for account identity
- Firestore for app state, user state, content, legal content, commerce data, and operational config
- Firebase Storage for media and uploads
- Cloud Functions for privileged writes, payment handling, AI execution, and owner operations
- Firestore and Storage rules for final client-side access boundaries

## 2. Product Runtime Map

```mermaid
flowchart TB
    subgraph Clients
        iOS["iOS (SwiftUI)"]
        Android["Android (Compose)"]
        Shared["Shared Kotlin models"]
    end

    subgraph Firebase
        Auth["Firebase Auth"]
        Firestore["Cloud Firestore"]
        Storage["Cloud Storage"]
        Functions["Cloud Functions"]
        AppCheck["App Check"]
    end

    subgraph External
        Apple["Apple App Store"]
        Google["Google Play"]
        Stripe["Stripe / Klarna"]
        Automation["Optional automation providers"]
        Manus["Optional Manus BYOS"]
        AI["Configured AI gateway and providers"]
    end

    Shared --> iOS
    Shared --> Android
    iOS --> Auth
    iOS --> Firestore
    iOS --> Storage
    iOS --> Functions
    Android --> Auth
    Android --> Firestore
    Android --> Storage
    Android --> Functions
    iOS --> AppCheck
    Android --> AppCheck
    Functions --> AI
    Functions --> Apple
    Functions --> Google
    Functions --> Stripe
    Functions --> Automation
    Functions --> Manus
```

## 3. Client Architecture

### iOS

The iOS client lives in `Skydown App/` and is organized around:

- `Views/` for SwiftUI surfaces
- `ViewModels/` for screen orchestration and state
- `Services/` for auth, AI, commerce, payments, music, orders, legal content, and integrations
- `Models/` for local domain structures
- `Utilities/` for design, localization, alerts, Keychain-backed storage, and platform helpers

### Android

The Android client lives in `androidApp/` and is organized around:

- `ui/screen/` for Compose screens
- `ui/viewmodel/` for state orchestration
- `data/` and `data/repository/` for Firebase, billing, legal, commerce, and AI interactions
- `ui/component/` for adaptive and reusable UI building blocks

### Shared Layer

The `shared/` module keeps selected domain contracts aligned across platforms. It is not the full
app business layer; it is a shared model surface where consistency helps more than platform-specific
freedom.

### Feature and presentation boundaries

The intended dependency direction is presentation → feature state/use cases → repository/adapter
contract → infrastructure implementation. Views compose native controls, bind state and dispatch
explicit actions. Stores/ViewModels own drafts, selection, loading/recovery and request lifetimes;
repositories/adapters own Firebase, provider and platform IO. SDK-free validation/domain contracts
must not construct network or database clients. Existing legacy roots that mix responsibilities
remain migration work, not an approved pattern for new code.

Home, music/artists/video, Studio, chat/support, AI/workflows, catalog/checkout/manual fulfillment,
profile and owner administration retain separate feature ownership. Shared design tokens and
native presentation leaves support consistent hierarchy and state semantics without moving role,
price, tax, payment or model-budget authority into a global UI helper. Source token parity and a
successful build are not proof of pixel-identical rendering or device performance.

Private feature state is bound to the current account/session generation. Async results must be
discarded when their originating context is stale; re-entry and reconnect must not silently
overwrite a newer draft or selection. This client-side discipline supplements, rather than
replaces, backend authorization and concurrent-write/revision checks.

## 4. Core Product Flows

### Auth and Session

1. User signs in through supported auth flow.
2. Auth state restores on launch.
3. User document, role, and plan context are loaded.
4. Clients gate surfaces based on role and entitlement.
5. Functions and rules remain the final authority for sensitive actions.

### AI and Agent

1. User sends a bot, FAQ, visual, or agent request.
2. Client includes account context and current entitlement state.
3. Default native text services now delegate to the server streaming callable before generation.
   Backend entitlement/quota checks and the estimated owner budget therefore apply to that source path.
   Confirmed EUR estimation configuration is required. Any configured reservation budget is not a
   universal provider/Firebase invoice cap. Source/build verification alone does not establish the
   deployed version or active limit; consult current execution evidence rather than historical
   budget numbers in architecture notes.
4. Provider execution runs only when allowed.
5. Usage, history, and operational signals are updated.
6. Client renders success, blocked, retry, or support-oriented states.

### Merch and Orders

1. Client loads the own Firebase catalog; retired Shopify imports and archived products are excluded.
2. User updates cart locally.
3. Order submission and hosted checkout preparation run through Functions.
4. Order records are stored server-side and scoped to `orderOwnerUid`.
5. Verified payment events update payment state. The owner manually orders production at PODpartner.
6. An owner-only callable records supplier reference, actual costs, tracking, revision and history.
   It does not contact or pay PODpartner. A separate private notification record tracks owner mail/push.
7. Native Shopify settings/clients are removed; remaining legacy backend helpers and historical schema
   fields are migration work, not a supported live supplier integration.

### Film Production and Post-production

The website offers the repository's public package catalog and prepares email drafts.
Native package inquiries are account-bound and store-validated when that additional policy
is enabled. The backend validates package identity and catalog version; client prices are
not written as authoritative prices. A stored inquiry does not confirm delivery, accept an
offer, or collect payment. See [production operations](skydown-angebotsbetrieb.md) for the
publication boundary, pricing sources and quality gates.

### Membership

1. Clients surface current plan and upgrade affordances.
2. Native store or hosted checkout flows initiate purchase depending on configured product path.
3. Server sync confirms purchase state and plan mapping.
4. Capability and quota state update from canonical backend truth.
5. Restore and support paths remain visible from Settings.

### Owner and Admin

Owner and admin flows include:

- role management
- AI runtime and prompt governance
- legal content settings
- membership and revenue operations
- commerce configuration
- runtime lockdown and budget protection

These controls are sensitive because they change system behavior for real users, not only internal dashboards.

## 5. Data and Trust Boundaries

SkyOS uses layered authority:

- UI gating reduces accidental misuse
- repositories and services scope which calls clients can make
- callable Functions own privileged mutations
- Firestore rules enforce document-level read/write rules
- Storage rules enforce upload slots, content types, size limits, and file naming rules
- runtime config can disable writes, uploads, registrations, or the broader system

Public catalog/customer-order presentation and private operating data are different contracts.
Supplier references, production costs, private notification records and reconciliation details
must not be published into customer-readable product/order documents. Payment confirmation and
financial transitions remain server-owned, regardless of what a picker or success animation shows.
Unknown actual costs stay unknown; estimates/reservations and owner operating targets are not a
guaranteed provider/Firebase invoice cap. The hygiene checkpoint did not import billing data,
change limits or verify deployed enforcement.

Important rule: if the UI hides an owner action but rules still allow a normal user to perform it,
SkyOS is not secure.

## 6. External Automation and AI Extensions

SkyOS supports optional external execution paths:

- account-scoped automation config for webhook-style flows
- owner-configurable provider routing and runtime policy
- optional Manus BYOS for agent execution on a per-account basis

These are additive layers. They should never silently weaken the default permission model or create
cross-account leakage.

## 7. Release-Critical Architecture Constraints

The architecture is only release-ready when:

- builds pass on both platforms
- Functions and rules tests are green
- role enforcement is proven outside the UI
- legal and support entry points resolve correctly
- billing and restore flows are validated on live store paths
- runtime kill switches and rollback paths are known to the owner team

For current operational commands and deploy guidance, see [backend.md](backend.md),
[deployment.md](deployment.md), and [release-checklist.md](release-checklist.md).

## 8. Framework Baseline

Local build-tooling source checkpoint, 2026-10-30: Android uses AGP built-in
Kotlin and the new DSL; shared Android uses the single-variant Android-KMP
library plugin with host tests explicitly enabled. Apple targets and the static
Shared framework contract are retained. Current verification and its limits are
recorded in [ci.md](ci.md); model inspection is not a full iOS application build.

| Surface | Current baseline |
| --- | --- |
| iOS | Swift/SwiftUI, iOS 18.5, Firebase iOS SDK 12.12.0, Google Sign-In 8.0.0 |
| Android | Kotlin 2.3.20 tooling / AGP built-in Kotlin, Compose BOM 2026.02.01, AGP 9.1.1, min SDK 26 / compile and target 37, Firebase BOM 34.11.0 |
| Shared | Kotlin Multiplatform with Android-KMP library plugin, Coroutines 1.10.2, Serialization 1.9.0 |
| Backend | Cloud Functions Gen 2, Node.js 22, Firebase Functions 7.2.5, Admin SDK 13.9.0, Genkit 1.33.0 |
| Delivery | GitHub Actions, Gradle 9.3.1, Xcode/SwiftPM, Fastlane, Firebase CLI 15.15.0 |

Versioned source files and lockfiles remain authoritative. Framework upgrades require both platform
builds, rules/functions tests, dependency/security review and store-policy validation; they are not
treated as documentation-only maintenance.

## 9. Current verification and remaining architecture work

The 2026-11-01 local checkpoint records 57 unique source guards and syntax parsing of all 80
production backend modules. Backend `build`/`lint`/`check:syntax` share the packaged
`functions/scripts/check-syntax.mjs` implementation; this is not ESLint, initialization of the
deployed Functions runtime or a behavioral/security test. The static-only preflight does not
install dependencies, compile apps or execute functional tests.

The separately recorded local native builds, Detekt and zero-finding Android lint report provide
compilation/static evidence only. Compiling test sources is not executing them; no new functional
or emulator tests were run during this hygiene pass. The SDK XML v3/v4 tooling warning remains
visible and unresolved. SwiftLint and ShellCheck were unavailable locally and were not run.

Large Settings/Home roots, incomplete localization and native accessibility/gesture/session/media
acceptance remain open. Existing role, upload-protection and privilege-projection backend changes
need their own suitable security validation before deployment. Neither dead-UI cleanup nor a green
syntax runner establishes whole-repository modularity, runtime safety or public release readiness.

Git snapshot/push, remote CI, signed store artifacts, installation and cloud deployment each need
their own explicit evidence and scope. See [ci.md](ci.md), the current execution checklist and
[preupdate-hygiene-2026-11-01.md](preupdate-hygiene-2026-11-01.md) rather than inferring those
milestones from the architecture diagram.
