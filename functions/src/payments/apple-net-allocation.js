"use strict";
const {isDeepStrictEqual} = require("node:util");
const {allocationContext} = require("../security/paid-ai-allocation");
const {normalizePaidPeriod, hash} = require("../security/paid-ai-period");
const {receiptKey} = require("../security/paid-ai-funding-policy");
const {fundingAmount, fingerprint} = require("./apple-allocation-policy");
const {readAllocationOwner, validateAllocationId} = require("./apple-allocation-access");
const {validateAppleSource, refsForSource} = require("./apple-allocation-source");
function createAppleNetAllocator(deps) {
  if (deps.enabled !== true) return async () => ({status: "disabled", credited: false});
  const {db, now = Date.now, readLifecycle, recordLifecycle} = deps;
  return async ({actorUid, uid, reportKey, expectedReportHash, expectedPeriod, requestId}) => {
    validateAllocationId(requestId);
    if (typeof uid !== "string" || !uid || uid.length > 128 || uid.includes("/") || !/^[a-f0-9]{64}$/.test(reportKey || "")) throw Error("apple_allocation_target_invalid");
    return db.runTransaction(async tx => {
      const actor = await readAllocationOwner({...deps, transaction: tx, uid: actorUid}), target = await readLifecycle(tx, db, uid);
      const [user, canonical, aiPolicy] = await tx.getAll(db.doc(`users/${uid}`), db.doc(`users/${uid}/entitlements/ai`), db.doc("adminConfig/aiPaidPolicy"));
      if (!user.exists || user.data().aiAccessEnabled === false || !["user", "subadmin"].includes(user.data().role) ||
          !["user", "subadmin"].includes(deps.resolveRole(user.data().role, user.data().isAdmin === true, user.data().email))) throw Error("apple_allocation_target_unavailable");
      const context = allocationContext({policy: aiPolicy.data(), entitlement: canonical.data(), now: now()});
      if (!context.allowed || context.period.provider !== "app_store" || !expectedPeriod || !isDeepStrictEqual(normalizePaidPeriod(expectedPeriod), context.period))
        throw Error("apple_allocation_purchase_changed_or_unverified");
      const refs = refsForSource(db, reportKey, context.period.productId);
      const [source, cohort, gate, config] = await tx.getAll(refs.source, refs.cohort, refs.gate, refs.policy);
      const policy = validateAppleSource({source: source.data(), cohort: cohort.data(), gate: gate.data(), policyData: config.data(),
        aiPolicy: aiPolicy.data(), reportKey, productId: context.period.productId, now: now(), forNewAllocation: true});
      if (expectedReportHash !== source.data().contentHash) throw Error("apple_allocation_review_changed");
      const amount = fundingAmount(context.terms, policy), receipt = receiptKey(context.period), uidHash = hash(uid);
      const allocationId = hash(JSON.stringify([reportKey, receipt, uidHash, context.termID]));
      const fundingRef = db.doc(`users/${uid}/aiPaidFunding/${context.termID}`), claimRef = db.doc(`aiFundingReceiptClaims/${receipt}`);
      const auditRef = db.doc(`appleNetAllocations/${allocationId}`), op = db.doc(`appleNetAllocationRequests/${hash(`${actorUid}:${requestId}`)}`);
      const evidenceRef = db.doc(`aiFundingEvidenceClaims/${hash(`apple_aggregate_allocation:${allocationId}`)}`);
      const [funding, claim, audit, prior, evidence] = await tx.getAll(fundingRef, claimRef, auditRef, op, evidenceRef);
      if (prior.exists && prior.data().allocationId !== allocationId) throw Error("apple_allocation_request_reused");
      if (funding.exists || claim.exists || audit.exists || evidence.exists || prior.exists) {
        if (!funding.exists || !claim.exists || !audit.exists || !evidence.exists || funding.data().status !== "available" || claim.data().status !== "confirmed" ||
            claim.data().source !== "apple_aggregate_allocation" || funding.data().appleAllocation?.allocationId !== allocationId ||
            funding.data().uidHash !== uidHash || funding.data().termId !== context.termID || claim.data().uidHash !== uidHash ||
            claim.data().termId !== context.termID || funding.data().proofHash !== claim.data().proofHash ||
            evidence.data().uidHash !== uidHash || evidence.data().termId !== context.termID || evidence.data().receiptKey !== receipt ||
            audit.data().uidHash !== uidHash || audit.data().allocatedNetEurMicros !== amount) throw Error("apple_allocation_existing_funding_review");
        if (!prior.exists) {
          recordLifecycle(tx, actor); recordLifecycle(tx, target);
          tx.create(op, {schemaVersion: 1, allocationId, actorUidHash: hash(actorUid), createdAtMillis: now()});
        }
        return {status: "duplicate_allocation", credited: false};
      }
      const s = source.data(), c = cohort.data(), next = s.allocatedNetEurMicros + amount, nextCohort = c.allocatedNetEurMicros + amount;
      if (!Number.isSafeInteger(next) || !Number.isSafeInteger(nextCohort) || next > s.limitEurMicros || nextCohort > c.limitEurMicros ||
          s.allocationCount >= policy.maxAllocations) throw Error("apple_allocation_net_exhausted");
      const binding = {allocationId, reportKey, contentHash: s.contentHash, cohortId: refs.cohort.id, policyHash: s.policyHash, aiPolicyHash: s.aiPolicyHash};
      const proofHash = fingerprint({binding, receipt, uidHash, termId: context.termID, amount});
      recordLifecycle(tx, actor); recordLifecycle(tx, target);
      tx.update(refs.source, {allocatedNetEurMicros: next, allocationCount: s.allocationCount + 1});
      tx.update(refs.cohort, {allocatedNetEurMicros: nextCohort});
      tx.create(fundingRef, {schemaVersion: 1, currency: "EUR", uidHash, termId: context.termID, proofHash, receiptKey: receipt, status: "available",
        fundingBasis: "apple_aggregate_allocation", allocatedNetEurMicros: amount, creditedEurMicros: context.terms.termBudgetEurMicros,
        reservedEurMicros: 0, operatingReserveEurMicros: context.terms.operatingReserveEurMicros,
        refundReserveEurMicros: context.terms.refundReserveEurMicros, verifiedAtMillis: now(), appleAllocation: binding});
      tx.create(claimRef, {schemaVersion: 1, currency: "EUR", uidHash, termId: context.termID, proofHash, status: "confirmed",
        source: "apple_aggregate_allocation", observedAtMillis: now(), evidenceId: allocationId});
      tx.create(evidenceRef, {schemaVersion: 1, uidHash, termId: context.termID, receiptKey: receipt});
      tx.create(auditRef, {schemaVersion: 1, ...binding, uidHash, termId: context.termID, receiptKey: receipt,
        allocatedNetEurMicros: amount, fundingBasis: "pooled_financing_not_individual_proceeds", approvedByUidHash: hash(actorUid), createdAtMillis: now()});
      tx.create(op, {schemaVersion: 1, allocationId, actorUidHash: hash(actorUid), createdAtMillis: now()});
      return {status: "allocated_from_approved_pool", credited: true, fundingBasis: "pooled_financing_not_individual_proceeds"};
    });
  };
}
module.exports = {createAppleNetAllocator};
