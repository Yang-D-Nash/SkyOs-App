# Native text routing and owner budget

## Source change

Both default native chat services now delegate to the existing `generateAiText` server streaming
adapter instead of invoking Firebase AI Logic directly. AppContainer/AppServices and default
ViewModel constructors continue using their existing facade. Visual generation remains on its
existing server route. There is no automatic direct-provider fallback or retry after denial,
disconnection or ambiguous completion.

The callable already invokes `runAuthorizedAiText`: authorization completes before generation.
Its usage transaction reserves estimated owner costs under `users/{uid}/aiBudget/{monthKey}`.
The prepared policy warns at 10 EUR and rejects reservations above 15 EUR. Without explicit EUR
estimate configuration it fails closed. Normal accounts now receive the backend's existing
entitlement/plan restrictions rather than the former direct text access; no new paid entitlement
or free-tier exception was introduced. Operator acceptance must include this behavior change.

## Limits and release requirements

- These changes are not deployed or installed. Existing installed apps can still use the old route.
- Client routing alone cannot revoke direct AI API access for old or modified clients. Provider/API
  restrictions and App Check configuration need separate review before claiming enforcement.
- Estimates are not actual provider charges. The text callable currently supplies a fixed estimate;
  input/output limits, model rates, possible model fallback and currency assumptions require review.
- `AI_ESTIMATE_CURRENCY=EUR` is a declaration, not proof that an estimate is accurate. Do not set it
  merely to unblock requests. No cloud environment settings were changed here.
- No guarantee covers all AI routes, external execution, account spending or Firebase billing.
- Failed/ambiguous requests retain reservations conservatively; no blind refunds or request replay.
- Current server entitlement, model availability, streaming final metadata and cancellation need
  operator verification. Missing server deployment/configuration must surface an error, not bypass it.

## Verification

Static routing guard and whitespace checks passed. Android `compileDebugKotlin` succeeded
(`/tmp/skyos-iphone-20261015.QGZGEM/ai-server-routing-android.log`). iOS compilation evidence is
recorded in the hygiene log after completion. No tests, provider requests or cloud deployment.
