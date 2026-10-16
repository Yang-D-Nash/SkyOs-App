# Existing iOS app update preparation — 2026-10-16

## Scope

Update the existing Apple app, not create a listing. Shop intentionally remains closed while seller
and invoice details are completed. The owner subsequently confirmed being signed in and requested
continuation: proceed with the Xcode App Store Connect binary-upload workflow after archive validation.
No cloud rollout, shop switch, review submission, phone installation or public release is included.
Actual upload outcome must be recorded after completion, not inferred from authorization.

## Verified evidence

- Source checkpoint on GitHub `main`: `a1386c0fa3b301e5812c90f257298b0d2511ca96`.
- Public Apple lookup: existing `Skydown x 22`, `com.skydown.ios`, live version 1.0.4.
- `bash scripts/release_identity_check.sh` passed, log `/tmp/skyos-release-identity-20261016.log`:
  source 1.0.5 (10053), display name 22kydwn, Firebase skydown-a6add and configured Apple team.
  No matching local archive was found by the identity script. Historical App Store Connect build
  usage was not queried; verify before choosing an upload build number.
- Info.plist, app entitlements and app privacy manifest passed `plutil -lint`. This is syntax
  validation, not an audit of App Privacy declarations or third-party data collection.
- Public privacy, terms, support and imprint pages returned HTTP 200. Text/legal accuracy was
  not certified by that availability check.
- Read-only live store config returned `isOpen: false`. Client defaults to closed when the flag
  is missing and shows a browse-only/paused ordering message. Normal customer Cart UI blocks checkout
  when closed. Owner/admin preview can bypass the UI pause; backend closure still rejects orders.
  No attempted order, payment or functional device test was performed.
- New backend invoice/outbox drafts are not wired into the existing customer handler and are not
  deployed. They are not part of the native release's functionality promises.

## Build

Release device compilation started with Xcode 27.1 (27A9275), existing resolved packages and
`CODE_SIGNING_ALLOWED=YES`, generic iOS device destination. Log:
`/tmp/skyos-ios-release-preparation-20261016.log`.
Result: **BUILD SUCCEEDED**. Built bundle readback: `com.skydown.ios`, 1.0.5 (10053).
`codesign --verify --deep --strict` passed; this local app uses an Apple Development identity,
not an App Store distribution export. Two warnings remain: `VideoHubView.swift:1538` explicitly
returns from an @ViewBuilder property; App Intents extraction was skipped because the app does
not depend on AppIntents.framework. Neither failed compilation; no fresh runtime claim follows.

A separate local archive completed with **ARCHIVE SUCCEEDED** at
`build/ios/Skydown-App-1.0.5-10053-20261016.xcarchive`, log
`/tmp/skyos-ios-update-archive-20261016.log`. Archive metadata readback confirms
`com.skydown.ios`, 1.0.5 (10053); deep/strict local signature verification passed.

Xcode export/upload completed using the existing account and `-allowProvisioningUpdates`:
**Uploaded Skydown App / EXPORT SUCCEEDED**, process exit 0.
Log `/tmp/skyos-ios-app-store-upload-20261016.log`. The uploaded archive is 1.0.5 (10053).
This is transport success, not App Store processing completion, review acceptance or publication.

### App Store Connect readback

The signed-in Chrome session was inspected on 2026-10-16. TestFlight shows version **1.0.5**,
build **10053**, status **Ready to Submit**, expiring in 90 days. Processing is therefore no longer
pending. The existing internal group Main is displayed (12 invites); no tester/group assignment
or invitation was changed during inspection. This TestFlight status is not App Store review approval.

The Apps page also displays a blocking notice: the Account Holder/Legal role must review and accept
the updated Paid Applications Schedule in Business, after accepting the latest Developer Program
License Agreement if required. No agreement was accepted on the owner's behalf. Distribution still
lists iOS 1.0.4 Ready for Distribution; no new 1.0.5 distribution-version form was created or saved.
Owner contract acceptance is required before continuing update submission preparation.

### Agreement resolved and update draft saved

After the owner reported acceptance, signed-in Business readback showed both Free Apps Agreement
and Paid Apps Agreement **Active** on 2026-10-16. No agreement was accepted by the assistant.

The 1.0.5 iOS distribution-version draft was created and build **10053** selected through Apple's
visible form. Release type was changed from Apple's automatic default to **MANUAL** before saving.
Existing rating was retained; no tester groups, sales availability, screenshots, pricing, bank/tax
forms or existing app description were changed. Only German is currently localized; no additional
localization was silently created.

German What's New saved:

> Überarbeitete Oberfläche und Navigation in Home, Musik, Video, Shop, Profil und Einstellungen. Verbesserte Musikdarstellung, Produktdetails und Auswahl von Farben, Größen und Mengen. Die Kollektion kann bereits angesehen werden. Bestellungen sind derzeit pausiert.

Existing review notes were preserved, with a clarification appended for update 1.0.5 (10053):
closed shop, browse-only customers, no invoice automation, server-backed AI streaming superseding
historical direct-client routing. Existing reviewer credentials were not printed or changed.
The saved page shows **Prepare for Submission**; **Add for Review was not clicked**.
Source/device/backend acceptance and review metadata gates below remain open.

Three upload-symbol warnings remain: missing matching dSYMs for `grpc.framework`, `grpcpp.framework`
and `openssl_grpc.framework`. The binary upload succeeded despite these warnings. Crash symbolication
inside those third-party libraries may be incomplete; do not describe the symbol upload as clean.
No automatic repeat upload, dependency upgrade or fabricated dSYM was attempted.

## Remaining release gates

1. Agreements and draft/build assignment are now confirmed. Preserve the successful archive and
   assess the symbol warnings separately. No need to accept the same contracts again or re-upload.
2. Operator acceptance on the actual candidate: launch/login, Home, Music/video playback, AI/consent,
   Profile/Settings/legal/account deletion, membership/restore if enabled, closed-Shop customer flow.
   Automated test suites remain unexecuted under the current owner instruction.
3. Confirm current server AI endpoints/config and public privacy disclosures match this native build.
   August direct-client Spark assumptions are obsolete. No broad Functions rollout to include drafts.
4. Confirm reviewer access, screenshots, privacy/age ratings, trader data and subscription products
   in App Store Connect; historical 4+ classification is not a fresh content assessment.
5. Authorized upload uses `config/ios-app-store-upload.plist`: explicit Apple team, automatic
   signing, no silent version/build renumbering. Review submission/publication remain separate.
   Never run this upload configuration during routine compilation/CI. No automatic release.
