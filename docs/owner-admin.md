# SKYDOWN · Owner and Admin

Current entry: [operating handbook](handbooks/de/betrieb.md), [cost handbook](handbooks/de/kosten.md),
[platform matrix](skydown-platform-sync.md) and [release operations](deployment.md).
For product scope, pricing decisions and release evidence, see [Product Owner](product-owner.md).
The [November release dossier](release/company-release-dossier-2026-11-06.md) and dated PDF
outputs are historical records, not evidence of live configuration.

Für Filmproduktion und Postproduktion: [SKYDOWN-Angebotsbetrieb und Produktionsstandard](skydown-angebotsbetrieb.md).
Anfragereferenzen, individuelle Angebote und die Abnahme von Lieferfassungen gehören in den geschützten
Projektvorgang. Sie werden nicht in den öffentlichen Paketkatalog oder die Merch-Verwaltung übernommen.

SkyOS includes powerful owner and admin surfaces. They exist to operate a live product, not to
act as a hidden debug panel. This document defines what those surfaces are for and how to use them safely.

## 1. Roles

SkyOS distinguishes between:

- `user`
- `subadmin`
- `admin`
- `owner`

The owner role is special because it can influence revenue, runtime safety, legal content, role
assignment, and operational recovery. It should be treated as production authority.

An assigned artist-page editor is not automatically an owner or a global administrator. Page-specific assignments and global roles are separate concerns. The UI can explain access, but backend authorization remains the final authority; do not use a hidden button as proof that a write is forbidden.

## 2. What Owner/Admin Controls Cover

Owner/admin surfaces in the repo include:

- AI prompt and runtime settings
- FAQ review and intelligence loops
- user role and quota management
- membership and revenue operations
- legal content settings
- the own Firebase merchandise catalog, shop availability and payment configuration
- manual PODpartner fulfillment, private supplier/cost records and customer-visible tracking
- runtime lockdown and budget response
- upload and system write control

These are high-trust controls. They affect real users, cost, and legal posture.

### Finding the correct workspace

Settings separates **Mein Konto / My account**, personal tools and **Administration** according to the current account's rights. The owner hub belongs to Administration rather than appearing above every personal page. Personal settings offer five short destinations: Profile, Plan, Notifications, Appearance and Help. The area chooser in the app bar can return directly to a selected section without scrolling through unrelated content.

Home's compact **Dein Bereich / Your space** keeps reminders, tasks, notes and owner briefing controls together. Errors, synchronization pauses and running work are not equivalent to an empty queue. The optional Tour/Guide helps explain the AI, Agent and workflow inputs; it does not replace the access or execution checks.

### Catalog, images and shop availability

1. Open the merchandise administration area with the assigned owner/admin rights and wait for a valid server-backed catalog state. If editing is paused because complete server data is missing, reload or investigate that state; do not force a write from a partial/cache-only view.
2. Maintain categories, pieces, variants, prices and images through the existing editors. Treat each offered size/colour combination as an explicit variant. Verify the customer-visible variant/image selection, not only the owner's product list.
3. Keep private production/fulfillment costs and supplier references in the private operations records. They must not be copied into public product or customer-readable order documents.
4. Review the configured selling price, currency, applicable tax/shipping display, payment/production/shipping costs and reserves before making a piece sellable. Unknown costs remain unknown, not zero. A calculated contribution margin is not final profit or a tax calculation.
5. Preview the product as a customer, including unavailable options and missing matching colour images. Archive retired pieces rather than casually deleting referenced catalog entries.
6. Open the shop deliberately only after catalog, legal, payment and fulfillment readiness have been checked. Product visibility and shop-open state are different settings; browsing a visible piece is not permission to start checkout.

The current commerce model is **own app/Firebase catalog plus manual PODpartner ordering**. No Shopify/WooCommerce store or automatic supplier ordering is required by this model. Remaining historical field names/references are compatibility or migration details, not a supported active Shopify workflow. Catalog editing does not automatically charge PODpartner or order production.

Product imagery stays in the existing gallery. Customers can inspect the supplied photo at 1–4× zoom with pan, reset and image navigation. This is not a generated 3D garment or an unseen reverse side. Add real model photographs through the same image administration when ready. Storage and delivery of those images still have their normal infrastructure costs; UI light/shadow does not make hosting free.

### Payment, manual production and tracking

Payment status is server-owned. A checkout return, a customer screenshot, a local success animation or an order record alone is not confirmation of settled payment. Do not use fulfillment completion or generic order deletion as a payment, refund or cancellation operation.

For an eligible, server-confirmed manual order:

1. Open order management and load the current order and private fulfillment revision.
2. Confirm the payment/order state and order the correct piece/variant with PODpartner yourself. The app's Save action does **not** perform or pay that external supplier order. Check the supplier's history before repeating an uncertain manual order; the app cannot guarantee deduplication of an action performed outside it.
3. Record the supplier reference and actual production/shipping/tax cost components with the correct currency. Preserve unknown fields as missing until real values are available.
4. Use the allowed status selector: **Vorbereitung → Produktion veranlasst → Versandt → Abgeschlossen**. Current policy permits valid next steps and corrections in the same stage, not arbitrary backward resets. Required references/tracking are enforced by the existing save path.
5. For shipment, select the carrier and enter the tracking number and, when available, a valid HTTPS tracking link. Review the customer preview before saving.
6. Wait for the server response. On a revision conflict, incomplete response or account/role change, reload and inspect the latest record rather than blindly repeating the write. Saved status and an unsaved draft are different.

Customers see the permitted fulfillment status and tracking fields, not the internal supplier reference or cost breakdown. Tracking is the information entered by the owner, not a new live carrier integration. The current product-detail delivery statement is up to six weeks from confirmed payment; keep actual store/legal promises consistent with the process and review them before selling.

The historical [manual-fulfillment implementation note](manual-merch-fulfillment.md) explains the contract, but its dated parity/rollout gaps must not be treated as the current build state. Current UI evidence is in the execution/hygiene checkpoints. Provider refund/dispute reconciliation, accounting and legally sufficient invoices still require their own verification; a saved order is not proof that all of these are complete.

## 3. AI Runtime Controls

Owner runtime controls can influence:

- primary and fallback provider choice
- quotas and history retention
- external automation policy
- confirmation requirements
- kill switches
- prompt and brand instructions

Best practice:

1. start conservative
2. observe real usage
3. widen capability only after cost, support, and trust impact are understood

The consumer UI is now chat-first: current-thread message field, Stop during a response, optional full request editor and compact management/help actions. The expanded editor explicitly starts a new chat; it is not a follow-up shortcut. Normal quota details are optional, but exceptional server reasons, warning/retry/reset guidance stay visible at the composer. Session-bound membership handoff is a UI protection, not replacement for server entitlements or store validation.

Do not declare all AI surfaces accepted based on the bot chat alone. The hygiene audit still identifies an unreferenced private Agent usage card; the completeness of Agent quota-detail access remains a separate UI/functional check. That finding does not establish whether the deployed server guards are active or inactive.

## 4. Agent and External Workflow Setup

SkyOS can bridge into external systems. Owner/admin should understand the boundary between:

- platform-owned runtime settings
- user-owned automation configuration
- optional Manus BYOS configuration

Safe operating rules:

- keep external workflows scoped per account
- do not reuse one user's configuration for another user
- do not enable automation paths without clear support and privacy language
- require confirmation for sensitive categories such as commerce or owner actions

Opening the workflow workspace, preparing a prompt, receiving a plan and executing an external action are different steps. A readable briefing or an Agent response is not proof that Activepieces ran successfully. Check the configured target, execution result, data scope and request identity; never copy private header secrets into team reports or customer screenshots. Optional providers do not waive the app's account, permission or cost checks.

## 5. Membership and Revenue Ops

The repo includes a membership command and revenue operations layer with:

- dashboards
- time series
- recommendations
- experiment start and completion
- recommendation rejection
- learnings
- lifecycle timeline
- hygiene controls

This is a decision surface, not automatic truth. Owner should use it to review signals, not to
blindly optimize conversion at the expense of trust.

### Cost monitoring and briefing interpretation

- Separate actual/reconciled project costs, estimated/reserved AI usage, revenue and available operating budget. A shop's gross revenue is not automatically spendable profit.
- **Missing, inaccessible or stale cost data is unknown — not 0 EUR.** Report the source, snapshot time and limitation. An app report is a momentary snapshot, not continuous billing telemetry.
- A Firebase console amount does not automatically appear in the app's owner briefing. Actual costs need an authorized, functioning cost source/import; do not scrape a number into a fake live total or activate a billing export merely to fill an empty card.
- The documented operating-cost direction uses a 5 EUR monthly owner-contribution target, not a guaranteed total invoice cap. Historical text-reservation/AI guards cover their specific paths, not all Firestore, Storage, transfer, Functions or automation charges. Read current runtime configuration and reconciliation evidence before relying on a limit.
- Chat traffic, listeners, image downloads/uploads, AI requests and external workflows can contribute to cost. Registered-user count alone does not bound usage or guarantee a free service at scale.
- Private and team briefings serve different audiences. Review artist identities, available data, dates and private user/order content before sharing, including through WhatsApp. A similarly named external artist is not an approved identity match.

See [owner operating-cost policy](owner-operating-cost-policy-2026-10-25.md) and [billing-export review](billing-export-cost-review-2026-10-25.md). These are dated evidence/plans: neither a new cost service nor a cost-increasing option was enabled by the 1 November UI/hygiene work. A new export/import, tariff or paid integration requires its own explicit decision and cost review.

### Chat, support and event notifications

Operate the existing person-to-person chat within its configured access, moderation, retention and usage policies. Group chat is a separate, **not enabled** feature expansion: membership/visibility rules, fanout cost limits, moderation, leaving/deletion and both native interfaces need a coherent contract before rollout. Do not add a decorative group button to imply that backend support exists.

Payment, preparation and shipment notifications should be derived from confirmed server events and respect recipient preferences, permissions and deduplication. Saving tracking is not proof that a customer received a push/email. Notification controls do not themselves prove the current server deployment, email delivery or invoice/legal readiness. Verify each delivery path separately before making a customer promise; retain a clear in-app order/support path if delivery is delayed.

## 6. Kill Switches and Incident Response

Critical live controls include:

- runtime lockdown
- registration disable
- upload disable
- user-write disable
- budget lockdown
- agent and AI kill switches

Use these when:

- abuse risk spikes
- cost risk spikes
- a payment or role bug escapes
- legal or data handling issues require a temporary halt

The product should degrade clearly, not silently.

An app-level usage/kill switch is not the same as a hard cloud-billing shutdown. Know which specific paths the deployed guard covers and how it fails when configuration/cost data cannot be read; do not infer an invoice ceiling from a UI badge.

## 7. Safe Operations Checklist

Before changing live owner settings:

1. confirm the user impact
2. confirm whether support needs context
3. confirm whether legal or billing copy is affected
4. confirm whether analytics and release notes need an update
5. make the smallest reversible change possible

Never use owner power as a shortcut around missing process.

## 8. Release Controls

Owner release approval should require:

- green client builds
- green Functions and rules tests
- real-device smoke on current release candidate
- legal text status known
- billing and restore verified on intended live rails
- rollback and support paths known

The canonical launch gate lives in [release-checklist.md](release-checklist.md).

The 1 November hygiene checkpoint documents successful local iOS compilation, Android compilation/static analysis and source/resource checks. It did not run new functional tests, send messages, make purchases, invoke models, install the later pass or deploy the server. A previous personal device check is not automatic acceptance of later code, payment flows or permission changes.

Repository/GitHub synchronization, remote CI, server rollout, device installation, store upload/review and public release are separate checkpoints. Do not label this local documentation as proof of a completed push, green remote CI or a public update. In particular, syntax checks do not accept the existing role/write/upload/privilege changes on the live backend. Preserve review evidence and remaining gaps with the release candidate.
