# Pause checkpoint — 2026-10-16

## Source, device and live are different states

Release intent: **update the existing App Store app**, not create a new listing. Public Apple
lookup on 2026-10-16 returned `Skydown x 22`, bundle `com.skydown.ios`, version 1.0.4.
The project currently declares marketing version 1.0.5 and build setting 10053. The next actual
archive must verify its resulting version/build against App Store Connect; no upload, review
submission or automatic release is part of this source checkpoint.

- Work remains on `main`. The worktree contains a large existing cross-app modernization diff,
  including new files. Nothing was discarded or mass-formatted during this pause.
  The owner subsequently authorized a GitHub checkpoint of this complete source state on `main`.
  See Git history/remote for the actual commit; this document does not assert a successful push
  before the remote readback. Commit CI is explicitly skipped under the standing no-tests instruction.
- Last recorded successful iPhone installation: `com.skydown.ios`, sequence 3916; Home footer removed
  and Settings close control corrected. No new build or installation during this pause.
- Customer confirmation handler exists in source. New invoice/outbox modules are drafts and are
  **not wired**, deployed or functionally accepted. See customer-order-communication-2026-10-16.md.
- No payment, email, supplier order, shop-open switch, cloud deployment or store release during pause.
- Historical live observations in earlier handoffs are not a fresh live-health guarantee.
- Precommit inspection covered 332 changed/new files (approximately 10.1 MB) and found no matches
  for the checked private-key, Stripe-secret, GitHub-token, SMTP-credential and service-key patterns.
  This limited pattern scan is not a complete secret/security audit.

## Next work, in order

Pause hygiene evidence: all six local boundary/component guards passed (shop, AI, Android
fulfillment, launch/briefing, Settings, screen components); Functions entry point and the five
customer-mail/invoice modules passed JavaScript syntax checks; `git diff --check` passed.
No test suites, app build, invoice PDF render or remote CI run were performed at this checkpoint.

1. Complete invoice/outbox wiring, private access Rules and recovery controls; collect actual legal
   seller details and determine tax treatment. Never invent identifiers or turn tax on automatically.
2. Add explicit customer invoice-email consent and confirmed billing recipient/address in iOS/Android.
3. Render and visually inspect invoice layouts; run permitted static checks. Functional tests remain
   with the operator unless newly authorized. Keep refunds/corrections and shipment messages visible
   as separate remaining work.
4. Verify the authorized GitHub checkpoint by comparing local HEAD to remote `main`.
   Successful local lint is not remote CI acceptance; the checkpoint deliberately skips CI.
5. Cloud rollout and iPhone installation are separate authorized steps; no historical order replay.

## Overall product

Design tokens, feature components and many branded screens have advanced. This is not proof that
every screen, account transition, customer order flow or Android counterpart is complete. User-to-user
chat, full device-flow acceptance, remaining large-root decomposition and the unresolved audit findings
are still open. Use modernization-execution-checklist.md and global-product-design-audit-2026-10-16.md
as the detailed inventory; do not substitute a fabricated completion percentage.
