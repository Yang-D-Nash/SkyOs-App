# Customer order communication — source implementation

Implemented a separate paid-order customer email handler, independent of owner notifications.
Only a transition to server-confirmed payment initiates it. Customer copy allowlists name,
email, purchased item names/colors/sizes/quantities and gross amounts. Line totals must agree
with subtotal, shipping and total in EUR. No supplier references, purchase costs or margins
enter customer mail. Copy explains manual production after payment and delivery within six weeks.

Private `orderCustomerNotifications/{orderId}` records are server-written and owner-readable.
A transaction claims the order before SMTP. Duplicate events do not blindly resend.
SMTP acceptance is explicitly not proof of inbox delivery. Missing SMTP, invalid order data,
ambiguous delivery and interrupted processing require operator review; automatic recovery and
an owner-facing recovery UI are not implemented. Existing paid orders are not backfilled.

## Remaining work before release

### Pause checkpoint (2026-10-16)

The following additional modules exist as **unwired drafts**, not a completed invoice feature:

- `paid-order-invoice.js`: DE/EUR/19% paid-advance validation and frozen customer/seller fields.
- `paid-order-invoice-pdf.js`: paginated PDFKit rendering; no preview rendered or visually accepted yet.
- `paid-order-invoice-repository.js`: transactional numbered records and create-only private PDF archive.
- `customer-order-outbox.js`: separate confirmation/invoice jobs, preparation retries, SMTP-ambiguity
  hold and safe pre-transport requeue. No scheduler/callable/trigger wiring or owner recovery UI yet.

`pdfkit` 0.20.2 is pinned in package.json/lockfile. The existing confirmation handler is still
the only customer-mail entry point wired in index.js. Do not assume the new outbox replaces it.
New modules have been included in CI syntax checking, but CI has not been run remotely.

Read-only live configuration inspection showed company name, support email, prefix and 19% rate
present, but no configured company address, tax number or VAT ID. The owner confirmed an individual
business without a commercial-register entry and no tax number; existence of a VAT ID remains
unresolved. Use Skydown as brand plus the full legal proprietor name, not brand alone.

The draft deliberately supports full invoices only: the domestic small-invoice exception up to
EUR 250 under section 33 UStDV has **not** been implemented. Do not infer that an identifier is
universally mandatory for every invoice, or that 19% eligibility has been tax-adviser verified.
Legal references: https://www.gesetze-im-internet.de/ustg_1980/__14.html and
https://www.gesetze-im-internet.de/ustdv_1980/__33.html.

Resume with: finish backend integration and private Rules, capture explicit invoice-email consent
and billing-address confirmation in both clients, review invoice series/advance-tax wording,
render the PDF and inspect every page. Recheck live settings before any explicitly authorized rollout.
Do not backfill historical paid orders or resend ambiguous SMTP outcomes automatically.

- This is deliberately a payment/order confirmation, **not an invoice**.
- Verify actual configured seller legal name/address and tax number or VAT ID; implement immutable
  numbered invoice records, correct paid-advance tax treatment, PDF rendering/archive and attachment.
- Add operational recovery for missing configuration and stale sending/preparing records without
  introducing automatic duplicate emails after ambiguous SMTP acceptance.
- Add customer shipment/tracking communication and verify support/contact/legal instructions.
- Targeted Functions/Rules deployment and an authorized end-to-end operator check remain outstanding.

Verification: JavaScript syntax, shop boundary guard and diff whitespace checks passed.
No test suites, production email, payment, cloud deployment or phone installation performed.
