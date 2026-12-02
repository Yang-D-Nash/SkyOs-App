"use strict";
const {createHash} = require("node:crypto");
const positive = value => Number.isSafeInteger(value) && value > 0;
function stateHash(state, accountID) {
  return createHash("sha256").update(JSON.stringify([accountID, state.provider, state.status, state.plan, state.productId,
    state.transactionId, state.originalTransactionId, state.environment, state.signedAtEpochMillis,
    state.currentPeriodStartEpochSeconds, state.currentPeriodEndEpochSeconds, state.cancelAtPeriodEnd === true,
    state.paidAiPeriod || null])).digest("hex");
}
function appleCurrentProof(state, {accountID, statusCode, reportedStatusCode = statusCode, requestedAt, checkedAt, renewalSignedAt, paidPeriodEnd}) {
  return {schemaVersion: 1, source: "app_store_server_api", accountID, statusCode, reportedStatusCode, requestedAt, checkedAt,
    renewalSignedAt, paidPeriodEnd, stateHash: stateHash(state, accountID)};
}
function assertAppleCurrentProof(state, now, fail, uid) {
  const proof = state?.currentStatusProof;
  if (proof?.schemaVersion !== 1 || typeof uid !== "string" || !uid || proof.accountID !== uid ||
      proof.source !== "app_store_server_api" || proof.stateHash !== stateHash(state, uid) ||
      !positive(proof.requestedAt) || !positive(proof.checkedAt) || proof.requestedAt > proof.checkedAt ||
      proof.checkedAt-proof.requestedAt > 15000 || proof.checkedAt > now+1000 || now-proof.checkedAt > 60000 ||
      !positive(proof.renewalSignedAt) || proof.renewalSignedAt > now+300000 || !positive(proof.paidPeriodEnd))
    fail("apple_current_status_unverified");
  const expected = {1: "active", 2: "expired", 3: "past_due", 4: "active", 5: "canceled"}[proof.statusCode];
  if (!Number.isInteger(proof.statusCode) || ![1, 2, 3, 4, 5].includes(proof.reportedStatusCode) || !expected || state.status !== expected ||
      (proof.statusCode !== 4 && proof.paidPeriodEnd !== state.currentPeriodEndEpochSeconds) ||
      (proof.statusCode === 4 && (proof.paidPeriodEnd > state.currentPeriodEndEpochSeconds || state.paidAiPeriod)) ||
      ([2, 3].includes(proof.statusCode) && proof.paidPeriodEnd*1000 > now)) fail("apple_current_status_inconsistent");
  return proof;
}
function appleObservationFields(state, previous = {}) {
  const proof = state.currentStatusProof;
  return {appleStatusCode: proof.statusCode, appleReportedStatusCode: proof.reportedStatusCode,
    appleStatusRequestStartedAtEpochMillis: Math.max(proof.requestedAt, Number(previous.appleStatusRequestStartedAtEpochMillis || 0)),
    appleStatusCheckedAtEpochMillis: Math.max(proof.checkedAt, Number(previous.appleStatusCheckedAtEpochMillis || 0)),
    appleRenewalSignedAtEpochMillis: proof.renewalSignedAt,
    applePaidPeriodEndEpochSeconds: proof.paidPeriodEnd, appleAutoRenewEnabled: state.cancelAtPeriodEnd !== true,
    appleCurrentProofHash: proof.stateHash};
}
module.exports = {appleCurrentProof, assertAppleCurrentProof, appleObservationFields};
