# Repository working agreements

## Branch and release policy

- Work on `main` unless the human explicitly requests a separate branch/worktree. Do not create permanent per-feature branches proactively.
- Never force-push, erase unrelated edits or treat source commits as production deployments.
- App installation, cloud/Rules deployment and store submission are separate operations requiring the user's corresponding scope.
- Respect the user's verification choice. The current workflow leaves functional tests to the operator; do not run test suites without renewed authorization. Clearly distinguish static checks, compilation and functional acceptance.

## Architecture

- Read `docs/architecture.md` and `docs/module-boundaries.md` before changing cross-feature structure.
- Views compose UI and bind state. Stores/ViewModels orchestrate feature state. Repositories/adapters own Firebase, provider and platform IO. Domain validation must not initialize network/database SDKs.
- No new feature logic in app composition roots or `functions/index.js`; wire focused modules there.
- Reuse feature components; do not create a global catch-all helper or dump unrelated business logic into shared UI.
- Follow existing native SwiftUI/Compose and KMP boundaries. Do not introduce a framework merely for fashion or label unimplemented architecture as complete.

## Commerce and data safety

- The selected commerce model is own app catalog plus manual PODpartner ordering. Do not add Shopify/WooCommerce or automatic production without an explicit product decision.
- Payment/financial state is server-owned. Private costs, supplier references and operational notification details must not enter customer-readable order/product documents.
- Unknown costs remain unknown; monetary calculations must carry currency/rounding semantics. Do not label contribution margin as final profit.
- Preserve existing order references; archive catalog pieces rather than deleting them by default. Never reset live data under a generic modernization request.
- Bind async private state to account context; discard stale responses and protect against concurrent edits.

## Handoff

- Run proportionate permitted static checks (`node scripts/check_shop_boundaries.mjs`, diff whitespace/syntax checks). A passing guard is not proof of runtime security.
- Report actual commit/branch state, compilation evidence, installation/deployment status and material remaining gaps. Keep `docs/modernization-execution-checklist.md` accurate.
