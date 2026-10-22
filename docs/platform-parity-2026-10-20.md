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
| Shop / cart / orders | Shared Firebase source; colour-first menus, real size options, explicit size choice and positive-price requirement; searchable six-piece pages, collapsed editorial, browsing while paused; 390-high gallery with name/price below and buyer controls immediately after | Remaining detail composition, checkout recovery, owner CRUD and fulfillment parity; visual acceptance |
| Video | Android catalogue metadata mapping/writing; customer filters for song/artist/channel/format/category, six-item pages; owner create/edit catalogue fields and song selector | iOS-matching visual composition, editor async save recovery, account-change/role acceptance and playback coordination |
| AI | Separate implementations | History pagination, account switching, streaming/errors, budgets and visual parity |
| User chat | iOS source exists; Android parity still outstanding | Native inbox/thread/moderation contracts and same feature gates |
| Settings / profile / auth | Notification status card replaces misleading Android permission toggle; system settings action, lifecycle refresh, German/English copy, separate value-only component | Remaining section order, forms, destructive actions and all role states; visual acceptance |
| Launch / legal / studio | Android interactive arrival replaced with dedicated iOS-shaped component: same title/body, 220/140 logo luminance mask, Home action, music/video/merch destinations, 620 max width, scroll/large-text support | OS splash, exact cards/background/typography and visual acceptance; legal/studio routes |

## Verification

Optional Android form-draft follow-up: explicit encrypted account-bound contact/
address save/restore/remove confirmations, separate from carts and pending checkout.
Account change clears visible address/message/payment choice; same-account profile
updates preserve current edits. UI collapsed by default. This is not automatic
restore or full iOS form parity; iOS affordance/localization reconciliation and
runtime acceptance remain open. See android-cart-contact-draft-2026-10-22.md.

Normal-cart persistence follow-up: separate encrypted guest/account selections,
server catalogue reconstruction, generation-bound restore, no silent line drops,
retry/confirmed discard UI and checkout block on persistence uncertainty. Guest
merge uses max quantity per same identity rather than summing. Does not clear
pending-checkout records. Release Kotlin and aggregate static guards passed;
form persistence/runtime acceptance still open. See android-cart-persistence-2026-10-22.md.

Pending checkout selection follow-up: minimal IDs/options/quantity snapshot stored
atomically with request reference before network. Unpaid terminal recovery reads
fresh server catalogue, validates identity/price/currency/availability/inventory,
never overwrites a nonempty cart. Paid outcomes do not restore a rebuy selection.
Explicit selection discard requires confirmed terminal state. Pre-checkout cart
persistence and full form/session-generation parity remain open. First shell-route
inventory is in parity-route-inventory-2026-10-22.md; P0 is not yet complete.

Android checkout continuation (2026-10-22): encrypted per-account pending request/
order/session references, persist-before-network V2 start, duplicate-start blocker,
server recovery/order verification, receipt-gated unaccepted-request closure and
recovery card. Browser returns no longer restore a new purchase or claim completion.
Full selection persistence, backend deployment verification and functional provider/
process-death acceptance remain open. See android-checkout-reference-recovery-2026-10-22.md.

2026-10-22 larger owner block: additional individual variants with stable draft
IDs/SKUs and mandatory zero-price/unavailable defaults; preserve every original
variant and financial/stock field, no persisted-variant deletion. Missing size
guides can be structured explicitly with blank values and reset independently.
The aggregate static guard and Android Release Kotlin compilation passed. See
parity-functional-status-2026-10-22.md for fresh evidence and concrete remaining
checkout/private-pricing/chat/AI/upload work. Owner visual checks are acknowledged
separately; no recorded checked build/state matrix covers later source changes.

Music discovery follow-up: six-artist windows for rail and search, matching iOS;
page reset on query/list change and clamped selection. Rail uses native snap
fling behavior, resets position for new page, and includes the selected checkmark
and per-artist accessibility tags. Song/video mappings are unchanged. Kotlin
Release/static design checks passed; visual/interaction acceptance remains open.

Profile follow-up: replaced fixed-height Android hero with content-driven minimum
286 and background-only match-parent layers; 22 padding, 96 avatar, 44 identity gap.
Role/plan, identity and social links stack at large text; bio unrestricted there.
This removes the interim 480-height workaround. Release Kotlin compilation passed;
actual light/dark/large-text screenshots and remaining profile differences are open.

Android profile gallery now uses the iOS eight-media window with previous/next,
reset on account/item-list change, and clamped page after removal. Profile hero's
normal height matches iOS minimum 286; large-text height increased and username
single-line restriction removed. Large-text identity layout still differs from
iOS adaptive stacking and needs visual acceptance; not full profile parity.

2026-10-22: Android owner can edit existing size-guide measurements, notes and
verification date in a dedicated disclosure. Shared cm-table validation gates UI
save and repository mutation, using the same original-checked product transaction.
No fabricated measurement or automatic verification date; absent guide stays absent.
Guide creation/structure editing and device acceptance remain open. Kotlin Release
compilation and shop static guard passed; no live Firebase writes performed.

2026-10-21: recovered GitHub main into a separate internal checkout because the
external source volume was absent. Owner product gallery now displays the existing
custom cover override, can select a gallery image as cover, or explicitly clear
the override. Save validates HTTPS and includes cover in the original-checked
transaction and dirty state. Existing files and live Firebase data are unchanged.

Android product-level gallery now supports photo-picker uploads, previews, ordering
and detachment, distinct from variant images. Both Firebase image array spellings
are updated together after original-document conflict checking; custom cover override
is preserved. Maximum eight images, account/product binding and explicit save remain.
No cloud uploads/writes were executed; discarded-upload cleanup remains outstanding.

Android owner workflow continuation: create-only product draft transaction with
stable UUID-based product/variant IDs, unique generated SKUs, chosen category and
explicit colour/size matrix (maximum 200 combinations). Product and all variants
start hidden/unsellable, EUR price zero; no private costs are invented or written.
Retry with the same draft ID cannot overwrite an existing product. Metadata/image
editing follows the existing maintenance path. Confirmed original-checked archive
disables product visibility/sale while preserving order/cost references; no delete.
Variant image ordering and detachment remain draft operations until save, with no
Storage deletion. Release Kotlin/static shop checks passed, no actual cloud writes.
Private pricing, product-level image editing, selective new variants and publication
readiness remain outstanding; this is not full owner or whole-app parity.

Android existing-variant image upload now uses the same editable-asset upload-slot
contract as iOS, via the existing image adapter and background preparation. Photo
picker results bind to product/variant and current account; save remains explicit,
with eight-image limit and previews. No upload was executed. Orphan cleanup for
uploaded-but-discarded drafts, image ordering/removal, product-level uploads and
functional upload/permission acceptance remain outstanding. Release Kotlin and
shop static checks passed; no deployment.

Android category metadata editor now creates hidden drafts and edits name,
subtitle, image URL, sort order and draft visibility. Category ID remains stable;
new slug derives from name, existing nonempty slug is preserved. Create-only or
full-original comparison is enforced in transactions; owner Rules remain write
authority. Existing visible categories cannot be hidden or deleted until a safe
product-reference protocol is implemented. UI preserves failed drafts and confirms
discard. Kotlin Release compilation and shop static guard passed; no cloud writes
or functional acceptance performed.

Settings root navigation now follows the iOS menu plus area explanation rather
than three horizontally competing segments. Guest/signed-in/owner visibility
remains role-bound; German/English descriptions match iOS. Catalogue dirty-back
confirmation now returns to inventory instead of dismissing the whole editor.
Visual acceptance and remaining settings/owner functionality are still open.

Android owner catalogue maintenance first slice: searchable six-record inventory,
colour/variant/image counts and name/description edits. Dedicated repository,
account-bound ViewModel and dialog-scoped lifecycle; server-only load and full
original-document comparison in the save transaction. Firestore owner rules remain
the write authority. No price/sale/cost mutations and no actual cloud write performed.
Existing variant colour/size/SKU and HTTPS image references are now editable in
individual disclosures. Save preserves IDs and all non-edited variant fields;
rejects duplicate size/colour pairs, duplicate local SKUs, malformed image URLs
and document conflicts. Create/archive, categories, image uploads, new variants
and private pricing remain outstanding. Release Kotlin compilation/static shop
guard passed; no live mutation or functional acceptance performed.

Existing-category assignment now reads `merchCategories` from the server and
edits the canonical `categoryId`, not the legacy display string. The product save
transaction reads the target category and checks existence and visibility for
visible products. Empty assignment is explicit. Category create/reorder/archive
and concurrent category removal reference protocols remain outstanding.

Video flow correction: Android now composes filters, player, collapsible film
selection, production calculator, collapsible equipment and collaborations in
iOS order. Hero destinations reveal their target disclosure before scrolling.
Selecting a film updates the in-page selection, collapses the list and scrolls
back rather than immediately opening a separate playback destination. Player's
explicit original/reel actions remain available. Full hero/control/row styling
and playback acceptance are still outstanding, so this is not visual parity.

Music navigation correction: Android's top-level route still opened a legacy hub
before the improved catalogue. That hub implementation is removed; Hub/Catalog
restore values both resolve directly to MusicScreen, without an extra back step.
Artist and Studio return to the catalogue; Studio remains reachable from Music.
Discovery headings/accent rules and adaptive focus actions now follow iOS.
Video catalogue controls stay visible while the six-item film selection is
collapsed by default; category options come from actual catalogue values.
Artist music/video catalogue also exposes existing category metadata. These
changes compile; screenshot/interaction acceptance remains outstanding.

Colour preview correction: live read-only audit confirmed 17 pieces, 33 colourways
and 149 variants with two image references each; sampled MAIN colour images returned
HTTP 200. iOS preview no longer requires a size and falls back only within the same
colour. Android shared model/Firestore mapping now preserves `imageURLs`; detail and
fullscreen galleries use colour-specific images and reset on image changes. Purchase
validation is unchanged. Swift syntax parsing, Android Release Kotlin compilation
and shop static guard passed. Full iOS build, device acceptance and store update remain
outstanding; no Firebase data was changed.

Android music entry now consumes the configured masthead eyebrow/title/subtitle/detail
instead of hardcoded heading-only text. Artist artwork uses the iOS fallback order
(hero, profile, configured hub image); focus has 240 minimum height at large text
and shared branded actions. Launch and music entry source passed Release Kotlin
compilation. These are source alignments, not screenshot or runtime acceptance.

Run `node scripts/check_platform_design_parity.mjs` and diff checks. Build a fresh
Android Release APK from the current source, verify package/version/signature.
The 2026-10-19 cached local build passed. Intermediate 2026-10-20 Release builds passed;
the later Home/focus/compact-song-row source passed `compileReleaseKotlin` on 2026-10-20.
Design parity guard passed (15 layout tokens and 18 colour roles). No visual acceptance yet.
Video metadata CRUD/filter/page changes and colour-first shop selection passed fresh
Release Kotlin compilation on 2026-10-20; static checks passed. No Firebase write or
backend deployment was performed for this platform-parity block.
Functional tests remain owner-operated. No cloud or App Store change is part of this work.

Shop browsing/detail component changes passed Release Kotlin compilation and the
design/shop static guards. Readiness messaging now uses the same positive-price
and resolved-selection condition as the cart action. Closed-store browsing does
not enable customer checkout. Gallery images remain product-level: per-colour
photos require corresponding source data; a colour picker does not invent photos.

Owner clarification: no APK handoff as the finished result before whole-app parity.
Intermediate binaries are compilation evidence only; do not present them as the identical app.

## Remaining acceptance

Every row requires matching screen captures on comparable viewport sizes in both
themes, plus loading/empty/error, guest/customer/owner and large-text states.
Do not mark the app identical before these comparisons and flow acceptance.
