# iOS / Android parity work

iOS is the owner-selected visual and functional reference. Matching colours, spacing,
typography, screen hierarchy, states and flows are required. Native OS permissions,
keyboard and accessibility scaling remain platform-owned. No claim of whole-app
parity follows from a successful build or equal tokens.

## Execution ledger

| Area | Current evidence | Required completion |
| --- | --- | --- |
| Design foundations | 15 numeric layout tokens and 18 light/dark colour roles aligned; motion entry/status/dock durations aligned | Light/dark screenshots and typography comparison |
| Music | Android reads existing song/artist metadata; shared catalogue, preview, clip menu, search and format filters; stale artist requests cancelled; iOS-sized artist rail, focus card and compact preview rows; retry and track loading/error states | Large-text states, Spotify/player recovery, row/video-card details, localization and visual acceptance |
| Artist | Shared song/video catalogue added; duplicate top-song list removed | Spotlight/player coordination, full visual comparison, editor parity |
| Home / navigation | Utility row moved ahead of services; numbered single-expansion chapters with matching copy and studio/merch actions | Hero, media, workspace, owner actions, navigation and state comparison |
| Shop / cart / orders | Shared Firebase source; Android colour-first menus, real size options, explicit size choice and positive-price requirement aligned | Product/gallery layout, checkout recovery, owner CRUD and fulfillment parity |
| Video | Android catalogue metadata mapping/writing; customer filters for song/artist/channel/format/category, six-item pages; owner create/edit catalogue fields and song selector | iOS-matching visual composition, editor async save recovery, account-change/role acceptance and playback coordination |
| AI | Separate implementations | History pagination, account switching, streaming/errors, budgets and visual parity |
| User chat | iOS source exists; Android parity still outstanding | Native inbox/thread/moderation contracts and same feature gates |
| Settings / profile / auth | Existing native screens | Section order, permissions, forms, destructive actions and all role states |
| Launch / legal / studio | Existing native screens | Branding, content, motion and routes |

## Verification

Run `node scripts/check_platform_design_parity.mjs` and diff checks. Build a fresh
Android Release APK from the current source, verify package/version/signature.
The 2026-10-19 cached local build passed. Intermediate 2026-10-20 Release builds passed;
the later Home/focus/compact-song-row source passed `compileReleaseKotlin` on 2026-10-20.
Design parity guard passed (15 layout tokens and 18 colour roles). No visual acceptance yet.
Video metadata CRUD/filter/page changes and colour-first shop selection passed fresh
Release Kotlin compilation on 2026-10-20; static checks passed. No Firebase write or
backend deployment was performed for this platform-parity block.
Functional tests remain owner-operated. No cloud or App Store change is part of this work.

Owner clarification: no APK handoff as the finished result before whole-app parity.
Intermediate binaries are compilation evidence only; do not present them as the identical app.

## Remaining acceptance

Every row requires matching screen captures on comparable viewport sizes in both
themes, plus loading/empty/error, guest/customer/owner and large-text states.
Do not mark the app identical before these comparisons and flow acceptance.
