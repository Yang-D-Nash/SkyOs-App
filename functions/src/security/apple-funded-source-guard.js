"use strict";
const {hash} = require("./paid-ai-period");
const {fingerprint, cohortKey} = require("../payments/apple-allocation-policy");
const {validateAppleSource, refsForSource} = require("../payments/apple-allocation-source");
async function readAppleFundedSource({transaction, firestore, uid, funding, context, policy, now}) {
  const a = funding?.appleAllocation;
  if (!a || !/^[a-f0-9]{64}$/.test(a.reportKey || "") || !/^[a-f0-9]{64}$/.test(a.allocationId || "") ||
      funding.fundingBasis !== "apple_aggregate_allocation" || a.cohortId !== cohortKey(a.reportKey, context.period.productId))
    return {allowed: false, reason: "paid_funding_source_invalid"};
  const refs = refsForSource(firestore, a.reportKey, context.period.productId);
  const [source, cohort, gate, config, audit] = await transaction.getAll(refs.source, refs.cohort, refs.gate, refs.policy,
    firestore.doc(`appleNetAllocations/${a.allocationId}`));
  try {
    validateAppleSource({source: source.data(), cohort: cohort.data(), gate: gate.data(), policyData: config.data(), aiPolicy: policy,
      reportKey: a.reportKey, productId: context.period.productId, now, forNewAllocation: false});
  } catch { return {allowed: false, reason: "paid_funding_source_requires_review"}; }
  const row = audit.data(), uidHash = hash(uid), amount = funding.allocatedNetEurMicros;
  const proofHash = fingerprint({binding: a, receipt: funding.receiptKey, uidHash, termId: context.termID, amount});
  if (!row || row.schemaVersion !== 1 || row.allocationId !== a.allocationId || row.reportKey !== a.reportKey ||
      row.contentHash !== a.contentHash || row.uidHash !== uidHash || row.termId !== context.termID || row.receiptKey !== funding.receiptKey ||
      row.allocatedNetEurMicros !== amount || funding.proofHash !== proofHash || a.contentHash !== source.data().contentHash ||
      a.policyHash !== source.data().policyHash || a.aiPolicyHash !== source.data().aiPolicyHash ||
      source.data().allocatedNetEurMicros < amount || cohort.data().allocatedNetEurMicros < amount)
    return {allowed: false, reason: "paid_funding_source_invalid"};
  return {allowed: true};
}
module.exports = {readAppleFundedSource};
