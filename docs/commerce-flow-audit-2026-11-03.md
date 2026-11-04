# Commerce and owner-operation flow audit — 3 November 2026

Local source review and targeted simulated tests only. This is one part of the whole-app review,
not a full device, payment-provider, tax, security or visual acceptance. No live data, purchase,
installation, push, store submission or deployment was performed.

## Concrete defect corrected

Android quantity/removal controls remained enabled while hosted checkout preparation or recovery
was running. `CartViewModel.cartReadyForMutation` previously checked only cart restoration/review,
not checkout submission/recovery/pending state. An eventual successful checkout clears the cart;
allowing selection edits during that interval could therefore discard a new local edit.

- `ui/model/CartMutationPolicy.kt` is an SDK-free policy for the frozen selection and bounded
  quantity changes. Restoration, unresolved review, active submission, active recovery and pending
  checkout independently block customer selection mutation. Quantities clamp the delta before
  addition, preventing integer overflow from extreme inputs, matching the existing iOS bounds.
- `CartUiState.canEditSelection` supplies the UI. `CartScreen` disables both quantity controls
  and removal. `CartViewModel` rechecks current persistence and checkout state before writing,
  rather than trusting an earlier rendered enabled flag.
- Existing iOS `CartViewModel` quantity/removal/clear methods already reject changes while
  `checkoutRequestID` is active. No iOS financial or session state was changed for this correction.
- No server price/payment/fulfillment authority was moved into the client policy.

## Mapped flow and evidence

| Flow | Source/model evidence reviewed | What the local checks establish | Still separate |
| --- | --- | --- | --- |
| Product → color/size → add | Native variant resolvers, `MerchCartAddition`, `MerchCartSelectionPolicy`, save-before-publish commit | Exact selection, unavailable/ambiguous selection rejection, quantity/capacity limits, failed-save retention and pending-checkout rejection in memory | Actual live catalog completeness, matching photographs, device picker/navigation |
| Cart → hosted checkout → browser return | Native resume store/record/codec, Android `CartViewModel`, pending persistence/verification, redirect correlation | Intent reservation, unresolved/terminal state separation, hostile-origin rejection, account-bound stale response protection in simulated Swift cases; Android policy freezes active selection | Real OS storage/process death, WebView/browser callbacks, hosted payment/3DS, SDK network/errors |
| Unknown result → recovery/retry | `CheckoutResumeStore`, `CheckoutRecoveryExecution`, request recovery contracts | No payment success inferred from a browser URL; unresolved intent is not silently submitted again; safe closed-without-order recovery in memory | Real callback races and provider/server eventual consistency |
| Paid order → customer status/tracking | Native order/fulfillment repositories and existing presentation contracts | Source routes private operations separately; revision-confirmed owner writes and explicit unknown delivery states are retained | Multi-device/live listener behavior, real notification/mail receipt, carrier tracking availability |
| Owner → fulfillment update | Native manual fulfillment stores, `manual-fulfillment` server normalization | Pure server rules reject skipped/regressive stages, missing supplier reference/tracking, arbitrary carrier and unsafe tracking links | Emulator Rules/transaction tests, native role/account changes, real backend deployment |
| Owner → price/cost decision | Existing catalog editor contracts and `merch-checkout` calculation/inventory tests | Pure test cases exercise margin-readiness/fee/shipping inputs, invalid stock/variants and late-payment review rules | Full category-reference concurrency protocol, current real cost completeness, billing reconciliation, accounting/tax acceptance |

Financial test outputs are estimates/contribution protection, not a guarantee of final profit or
a guarantee that current live catalog inputs are correct. Unknown private costs remain unknown.

## Actual local execution

1. `bash scripts/tests/run-commerce-flow-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-11-03/commerce-flow-memory`
   passed all three Swift runners: production checkout store/codec/recovery in memory, variant/cart
   addition/persistence behavior, and redirect correlation/parser cases. The Firestore DocumentID
   module is a compile-only shim; default network factory implementations fail immediately if used.
   No OS Keychain or payment/model/network calls occurred.
2. `node --test functions/tests/manual-fulfillment.local.test.js functions/tests/merch-checkout.test.js`
   passed **18/18** tests. The calculation runner evaluates an isolated source snippet in a VM,
   not the deployed Functions entry point. No Stripe or Firebase service is initialized.
3. `check_android_checkout_pending.mjs`, `check_cart_media_handoff.mjs`, `check_shop_boundaries.mjs`
   and diff whitespace checks passed. The Android checkout guard now includes the frozen-selection
   wiring. These checks inspect source; they are not SDK/UI/runtime tests.
4. New Android `com.nash.skyos.ui.model.CartMutationPolicyTest` adds four targeted cases for edit
   readiness, each independent blocking state, normal quantity bounds and extreme delta/prior
   quantity overflow protection. The coordinating audit records its actual Gradle execution result.

Logs are outside Git on the SSD: `commerce-flow-memory.log`, `commerce-finance-local.log` under
`/Volumes/SkyOS-Workspace/IDE/CI-2026-11-03/`. Parent audit owns native builds, aggregated Android
tests, any explicitly local emulator run and the whole-app evidence matrix.

## Remaining material risks

- Static policy/unit success does not prove real checkout, all error/reconnect paths, native
  accessibility, process death, screen reader, device performance or full cross-platform parity.
- Full catalog/category publication and private pricing/finance CRUD parity still need their own
  implementation/acceptance, including concurrent category/reference changes.
- Genuine current supplier costs, shipping, tax setup and real billing snapshots are operational
  inputs, not values generated by this test pass. No guarantee of no losses is made.
- Real invoice, mail, push and shipping transitions require separate sandbox/device/provider
  evidence; no customer order was modified to manufacture that evidence here.
