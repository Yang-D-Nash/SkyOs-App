# 22kydwn / SkyOS Architecture

For day-to-day dependency direction, feature ownership, static enforcement and the main-only branch
policy, see [module-boundaries.md](module-boundaries.md). Repository execution rules live in `AGENTS.md`.

22kydwn is a native mobile product system with Firebase as the operational backbone. It is built to
keep user experience fast and expressive while moving authority for sensitive behavior into backend
services, rules, and owner-governed runtime controls.

Source architecture updated 2026-10-15. The latest local consolidation compiles on iOS and Android;
it is not a production deployment or functional acceptance. Store versions are not verified here.
See [consolidation-2026-10-15.md](consolidation-2026-10-15.md) for evidence and remaining limitations.

## 1. System Overview

SkyOS consists of:

- an iOS app built with SwiftUI
- an Android app built with Jetpack Compose
- a Kotlin Multiplatform shared module for shared models and domain helpers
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
        AI["Genkit / Gemini runtime"]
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
   This is not deployed or runtime-verified; confirmed EUR estimation configuration is required, and
   the 15 EUR reservation budget is not a universal provider/Firebase invoice cap.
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

| Surface | Current baseline |
| --- | --- |
| iOS | Swift/SwiftUI, iOS 18.5, Firebase iOS SDK 12.12.0, Google Sign-In 8.0.0 |
| Android | Kotlin 2.3.20, Compose BOM 2026.02.01, AGP 9.1.1, SDK 26-36, Firebase BOM 34.11.0 |
| Shared | Kotlin Multiplatform, Coroutines 1.10.2, Serialization 1.9.0 |
| Backend | Cloud Functions Gen 2, Node.js 22, Firebase Functions 7.2.5, Admin SDK 13.9.0, Genkit 1.33.0 |
| Delivery | GitHub Actions, Gradle 9.3.1, Xcode/SwiftPM, Fastlane, Firebase CLI 15.15.0 |

Versioned source files and lockfiles remain authoritative. Framework upgrades require both platform
builds, rules/functions tests, dependency/security review and store-policy validation; they are not
treated as documentation-only maintenance.
