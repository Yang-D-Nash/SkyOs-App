"use strict";
const {allocationContext} = require("./paid-ai-allocation");
const {hash, normalizePaidPeriod} = require("./paid-ai-period");
const {normalizeFundingProof, receiptKey} = require("./paid-ai-funding-policy");
const {isDeepStrictEqual} = require("node:util");
// Internal port for an independently verified, account-attributed NET receipt importer.
// Not exported as a callable/webhook; client claims/gross StoreKit prices are never inputs.
function createVerifiedFundingRecorder({db, readLifecycle, recordLifecycle, now = Date.now}) {
  return async ({uid, proof, expectedPeriod}) => {
    if (typeof uid !== "string" || !uid || uid.length > 128 || uid.includes("/")) throw Error("funding_account_invalid");
    return db.runTransaction(async tx => {
    const at = now(), barrier = await readLifecycle(tx, db, uid);
    const root = db.doc(`users/${uid}`);
    const [user, canonical, policy] = await tx.getAll(root, root.collection("entitlements").doc("ai"), db.doc("adminConfig/aiPaidPolicy"));
    if (!user.exists) throw Error("paid_account_unavailable");
    const context = allocationContext({policy: policy.data(), entitlement: canonical.data(), now: at});
    if (!context.allowed) throw Error(context.reason);
    if (expectedPeriod && !isDeepStrictEqual(normalizePaidPeriod(expectedPeriod), context.period)) throw Error("funding_entitlement_changed");
    const normalized = normalizeFundingProof(proof, context.period, at);
    if (!normalized) throw Error("funding_proof_unverified");
    const receipt = receiptKey(context.period), proofHash = hash(JSON.stringify(normalized)), uidHash = hash(uid);
    const ref = root.collection("aiPaidFunding").doc(context.termID), claimRef = db.doc(`aiFundingReceiptClaims/${receipt}`);
    const evidenceRef = db.doc(`aiFundingEvidenceClaims/${hash(`${normalized.source}:${normalized.evidenceId}`)}`);
    const [funding, claim, evidence] = await tx.getAll(ref, claimRef, evidenceRef);
    const assertEvidenceOwner = () => {
      if (evidence.exists && (evidence.data().receiptKey !== receipt || evidence.data().uidHash !== uidHash || evidence.data().termId !== context.termID))
        throw Error("funding_evidence_already_claimed");
    };
    const claimEvidence = () => {
      if (!evidence.exists) tx.create(evidenceRef, {schemaVersion: 1, uidHash, termId: context.termID, receiptKey: receipt});
    };
    if (claim.exists) {
      const c = claim.data();
      if (c.schemaVersion !== 1 || c.uidHash !== uidHash || c.termId !== context.termID || c.currency !== "EUR" || !funding.exists)
        throw Error("funding_claim_conflict_or_missing_state");
      assertEvidenceOwner();
      if (c.proofHash === proofHash) {
        if (!evidence.exists) throw Error("funding_evidence_state_missing");
        return {status: "duplicate", credited: false};
      }
      if (!Number.isSafeInteger(c.observedAtMillis) || normalized.observedAtMillis < c.observedAtMillis)
        throw Error("funding_proof_stale");
      // Any changed financial evidence freezes, never silently refills/unfreezes a used receipt.
      recordLifecycle(tx, barrier);
      claimEvidence();
      tx.update(claimRef, {status: "frozen", changedProofHash: proofHash, changedEvidenceId: normalized.evidenceId, observedAtMillis: normalized.observedAtMillis});
      tx.update(ref, {status: "frozen", reviewReason: "funding_evidence_changed"});
      return {status: "frozen", credited: false};
    }
    assertEvidenceOwner();
    if (evidence.exists) throw Error("funding_evidence_already_claimed");
    if (funding.exists || normalized.status !== "reconciled") throw Error("funding_not_creditable");
    const refund = context.terms.refundReserveEurMicros;
    const operating = context.terms.operatingReserveEurMicros, credit = context.terms.termBudgetEurMicros;
    if (!Number.isSafeInteger(refund) || refund < 0 || !Number.isSafeInteger(credit + operating + refund) ||
        credit + operating + refund > normalized.netEurMicros || normalized.netEurMicros < context.terms.netRevenueFloorEurMicros)
      throw Error("funding_net_insufficient_or_terms_unreviewed");
    recordLifecycle(tx, barrier);
    claimEvidence();
    tx.create(claimRef, {schemaVersion: 1, currency: "EUR", uidHash, termId: context.termID, proofHash,
      status: "confirmed", observedAtMillis: normalized.observedAtMillis, source: normalized.source, evidenceId: normalized.evidenceId});
    tx.create(ref, {schemaVersion: 1, currency: "EUR", uidHash, termId: context.termID, proofHash, receiptKey: receipt,
      status: "available", netEurMicros: normalized.netEurMicros, creditedEurMicros: credit, reservedEurMicros: 0,
      operatingReserveEurMicros: operating, refundReserveEurMicros: refund, verifiedAtMillis: at});
    return {status: "credited", credited: true};
    });
  };
}
module.exports = {createVerifiedFundingRecorder};
