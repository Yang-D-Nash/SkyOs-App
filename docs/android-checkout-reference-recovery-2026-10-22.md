# Android checkout reference recovery — 2026-10-22

## Implemented

- Before network start, save a UUID request reference atomically, encrypted with
  Android Keystore AES-GCM. Account UID is authenticated associated data; per-account
  files are hashed and stored under `noBackupFilesDir`. No customer address, card
  information, price authority or checkout URL is stored here.
- Use `startMerchCheckoutV2` with the persisted request ID/protocol version and
  explicit account checks. No fallback to legacy start. Existing pending reference
  or storage/decryption uncertainty blocks additional order submissions.
- After response, persist order/session references before opening checkout. Initial
  and recovered URLs require HTTPS `checkout.stripe.com` without user information.
- Recovery uses `recoverMerchCheckoutRequest`, then a server-only `orders` read,
  matching owner UID and known session/order IDs. Only `confirmed` establishes paid;
  `failed`/`expired` are terminal unpaid. Other states remain blocked.
- User-confirmed closure calls the existing V2 `close_without_order` action. Local
  reference is removed only for a matching request/protocol/closure receipt. An
  `order_exists` response keeps the blocker and never cancels an order.
- Browser success/cancel is a reconciliation trigger, not proof of payment or
  non-payment. The former cancel->restore/rebuy path is removed.
- Recovery card remains accessible with an empty cart and offers server checking,
  reopening a recovered session, or explicit unaccepted-request closure.

## Important remaining work / release gate

Follow-up: the pending checkout now also persists its minimal selection (product,
variant, size, colour, quantity) atomically with the pre-request reference. Only
after server-confirmed unpaid closure is it reconstructed from server catalogue
data with matching IDs, positive current price/currency, visibility/availability
and inventory checks. Paid outcomes do not restore a rebuy selection. Existing
nonempty carts are never overwritten. Explicit discard releases the stored
selection only after authoritative terminal status/closure receipt.

Follow-up: ordinary carts now also persist minimal selections with separate
guest/account scope; see android-cart-persistence-2026-10-22.md. Operator acceptance
for restart, account switching and storage failure is still outstanding.
This block does not restore shipping/contact forms or claim full iOS resume parity.
Same-user session-generation acceptance remains outstanding. Unknown/corrupted records stay
blocked; no automatic clearing that could create a duplicate order.

The deployed versions/availability of `startMerchCheckoutV2` and
`recoverMerchCheckoutRequest` were not verified or changed in this block. Do not
install/release this client as commerce-ready before confirming compatible backend
deployment and operator acceptance. Errors intentionally do not fall back to the
legacy protocol. Native copy currently needs remaining-language localization.

Verify manually: start/response loss, restart, browser cancel/success/spoofed return,
late provider confirmation, account switch, Keystore failure, closure-vs-start race,
existing order, expired session, disabled/unavailable backend and repeat taps.
No payment, provider or functional test was performed. No cloud deployment/write.

## Verification

Release Kotlin compilation passed. Targeted source guard covers encrypted
non-backup persistence, pre-request save ordering, V2 ID wiring, server-only
verification and removal of redirect-as-completion paths. Aggregate static checks
passed; these do not validate Keystore operation, process death or payment races.
