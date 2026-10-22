# Functional parity checkpoint — 2026-10-22

## Evidence and scope

The owner has performed visual checks. Those checks are acknowledged; the exact
installed build and checked state matrix are not recorded. Subsequent source
changes are not automatically covered by that acceptance. No functional suites,
device installation, cloud write or deployment was performed in this block.

## Implemented in this block

- Existing Android products can receive a single additional colour/size variant.
  IDs and SKUs are generated once in draft state. New variants are always price
  zero and unavailable, including when the parent product is currently visible.
- Save preserves all pre-existing variant IDs and their price, stock, currency
  and sale fields. Deleting a persisted variant is not allowed through this path.
  Only new unsaved variants can be removed. Maximum 200 variants per product;
  duplicate combinations/SKUs are rejected and the complete original product is
  compared in the Firestore transaction.
- Missing size guides can be prepared with an explicit size/measurement-point
  structure. Measurements, note and verification date are not fabricated.
  Invalid tables block save; pending table changes can be reverted independently.
- A dedicated maintenance source-boundary guard now checks module size,
  presentation/adapter separation, original/account checks, protected new-variant
  defaults, no destructive product deletion and no private-price payload fields.

## Verification

`node scripts/check_device_free_quality.mjs` completed successfully, including
the new maintenance guard and Apple strings/privacy syntax checks.
`:androidApp:compileReleaseKotlin` completed successfully (5 seconds, 17 tasks).
`git diff --check` passed. These are source/compilation evidence, not runtime
authorization, concurrency, payment or upload acceptance.

## Concrete remaining work

1. Checkout recovery: Android `CartViewModel.pendingHostedCheckoutItems` is
   in-memory and cleared on redirect; iOS has separate persisted resume,
   verification and request-recovery modules. Port the complete account/request/
   session contract before claiming parity. Do not treat redirects as paid state.
2. Owner pricing/publication: Android maintenance still deliberately excludes
   private cost/pricing-plan editing, customer price changes and sale enablement.
   These need the same private document boundary, monetary validation and
   readiness gates as iOS, not a free-form public price field.
3. Chat/AI: native Android user-chat contracts/inbox/moderation and AI history,
   streaming, budget/recovery behavior remain outstanding in the parity ledger.
4. Upload lifecycle: discarded uploads may remain unreferenced in Storage;
   implement safe operation-scoped cleanup without deleting shared image URLs.
5. Catalogue details: category hide/delete reference protocol; changing an
   existing size-guide structure; publication readiness and role-revocation
   acceptance. Local maintenance SKU uniqueness is per-piece, not global.
6. Screen/flow details: remaining Home/Artist/Settings/Studio/legal and media
   control differences must be reconciled. Owner visual approval and functional
   acceptance should be tracked separately for the relevant installed version.

No overall 1:1 or release-readiness claim follows from this checkpoint.
