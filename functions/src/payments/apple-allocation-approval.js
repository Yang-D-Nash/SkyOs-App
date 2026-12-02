"use strict";
const {allocationPolicy, aiPolicyFingerprint, reportSummary, fingerprint, cohortKey, reportPeriodKeys} = require("./apple-allocation-policy");
const {readAllocationOwner, validateAllocationId} = require("./apple-allocation-access");
const {hash} = require("./store-net-values");
function createAppleAllocationApproval(deps) {
  if (deps.enabled !== true) return async () => ({status: "disabled", credited: false});
  const {db, now = Date.now, recordLifecycle} = deps;
  return async ({actorUid, reportKey, expectedReportHash, expectedPolicyRevision, expectedPolicyHash, expectedAiPolicyHash,
    requestId, acknowledgePooledFinancing, acknowledgeNotBankPayout}) => {
    validateAllocationId(requestId);
    if (!/^[a-f0-9]{64}$/.test(reportKey || "") || !/^[a-f0-9]{64}$/.test(expectedReportHash || "") ||
        acknowledgePooledFinancing !== true || acknowledgeNotBankPayout !== true) throw Error("apple_allocation_approval_unconfirmed");
    return db.runTransaction(async tx => {
      const barrier = await readAllocationOwner({...deps, transaction: tx, uid: actorUid});
      const sourceRef = db.doc(`appleNetAllocationReports/${reportKey}`), op = db.doc(`appleNetAllocationApprovals/${hash(`${actorUid}:${requestId}`)}`);
      const [config, ai, report, gate, source, prior] = await tx.getAll(db.doc("adminConfig/appleNetAllocationPolicy"), db.doc("adminConfig/aiPaidPolicy"),
        db.doc(`storeProceedsReports/${reportKey}`), db.doc(`storeProceedsReportGates/${reportKey}`), sourceRef, op);
      const policy = allocationPolicy(config.data()), policyHash = fingerprint(policy), aiHash = aiPolicyFingerprint(ai.data());
      if (expectedPolicyRevision !== policy.revision || expectedReportHash !== report.data()?.contentHash || report.data()?.reportKey !== reportKey) throw Error("apple_allocation_review_changed");
      if (expectedPolicyHash !== policyHash || expectedAiPolicyHash !== aiHash) throw Error("apple_allocation_review_changed");
      const summary = reportSummary({report: report.data(), gate: gate.data(), policy, now: now()});
      if (prior.exists && (prior.data().reportKey !== reportKey || prior.data().policyHash !== policyHash || prior.data().reportHash !== expectedReportHash))
        throw Error("apple_allocation_request_reused");
      if (source.exists) {
        const s = source.data();
        if (s.status !== "approved" || s.contentHash !== expectedReportHash || s.policyHash !== policyHash || s.aiPolicyHash !== aiHash)
          throw Error("apple_allocation_source_reapproval_forbidden");
        if (!prior.exists) {
          recordLifecycle(tx, barrier);
          tx.create(op, {schemaVersion: 1, reportKey, reportHash: expectedReportHash, policyHash, actorUidHash: hash(actorUid), createdAtMillis: now()});
        }
        return {status: "already_approved", credited: false};
      }
      if (prior.exists) throw Error("apple_allocation_approval_state_missing");
      const periodRefs = reportPeriodKeys(report.data()).map(id => db.doc(`appleNetAllocationPeriodClaims/${id}`));
      const claims = await tx.getAll(...periodRefs);
      if (claims.some(c => c.exists)) throw Error("apple_allocation_fiscal_source_already_claimed");
      recordLifecycle(tx, barrier);
      for (const ref of periodRefs) tx.create(ref, {schemaVersion: 1, reportKey, contentHash: expectedReportHash});
      tx.create(sourceRef, {schemaVersion: 1, currency: "EUR", status: "approved", reportKey, contentHash: expectedReportHash,
        gateRevision: gate.data().revision, policyHash, aiPolicyHash: aiHash, policyRevision: policy.revision,
        reportNetEurMicros: summary.netEurMicros, limitEurMicros: summary.limitEurMicros,
        validUntilMillis: summary.validUntilMillis,
        allocatedNetEurMicros: 0, allocationCount: 0, approvedByUidHash: hash(actorUid), approvedAtMillis: now()});
      for (const productId of policy.productIds) tx.create(db.doc(`appleNetAllocationCohorts/${cohortKey(reportKey, productId)}`), {
        schemaVersion: 1, reportKey, productId, contentHash: expectedReportHash, currency: "EUR",
        limitEurMicros: Math.max(summary.netByProduct[productId] || 0, 0), allocatedNetEurMicros: 0,
      });
      tx.create(op, {schemaVersion: 1, reportKey, reportHash: expectedReportHash, policyHash, actorUidHash: hash(actorUid), createdAtMillis: now()});
      return {status: "approved_for_pooled_financing", credited: false};
    });
  };
}
module.exports = {createAppleAllocationApproval};
