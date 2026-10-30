import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
import textRoute from '../functions/src/security/vertex-text-route.js';

// Static configuration validation only: no Firebase, provider, or billing IO.
const file = new URL('../functions/config/operating-cost-policy.json', import.meta.url);
const policy = JSON.parse(readFileSync(file, 'utf8'));
const amount = value => Number.isSafeInteger(value) && value > 0;
assert.equal(policy.schemaVersion, 1);
assert.equal(policy.currency, 'EUR');
assert.equal(policy.deploymentStatus, 'local_only_not_enforced');
const owner = policy.ownerContribution;
assert.ok(amount(owner.monthlyTargetEurMicros));
assert.ok(amount(owner.warningEurMicros));
assert.ok(amount(owner.reviewEurMicros));
assert.ok(owner.warningEurMicros < owner.monthlyTargetEurMicros);
assert.equal(owner.reviewEurMicros, owner.monthlyTargetEurMicros);
assert.equal(owner.hardInvoiceCap, false);
assert.equal(owner.automaticIncreaseAllowed, false);
assert.equal(policy.funding.unknownCostIsZero, false);
assert.equal(policy.funding.grossSalesAreAvailableBudget, false);
assert.equal(policy.funding.automaticRevenueBasedExpansion, false);
assert.equal(policy.funding.requireVerifiedNetReceipts, true);
assert.equal(policy.funding.requireOperatingAndRefundReserve, true);
assert.equal(policy.billingExport.activationApproved, false);
assert.equal(policy.aiTextRoute.monthlyReservationEurMicros, 2000000);
assert.equal(policy.aiTextRoute.perRequestReservationEurMicros, 30000);
assert.equal(policy.aiTextRoute.includesOwnerAndStaff, true);
assert.equal(policy.aiTextRoute.invoiceCap, false);
assert.equal(policy.aiTextRoute.monthlyReservationEurMicros, textRoute.MONTHLY_EUR_MICROS);
assert.equal(policy.aiTextRoute.perRequestReservationEurMicros, textRoute.RESERVATION_EUR_MICROS);
assert.equal(policy.aiTextRoute.model, textRoute.MODEL);
assert.equal(policy.aiTextRoute.location, textRoute.LOCATION);
for (const value of Object.values(policy.subscriptions)) assert.equal(value, false);
assert.equal(new Set(policy.scope).size, 6);
for (const category of ['ai', 'firestore', 'storage', 'network', 'functions', 'automation']) {
  assert.ok(policy.scope.includes(category));
}
console.log('Operating policy valid; the global 5-EUR target is not an invoice cap. Text-route rollout is tracked separately.');
