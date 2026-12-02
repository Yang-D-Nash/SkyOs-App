"use strict";
const {allocationPolicy, aiPolicyFingerprint, fingerprint, cohortKey, integer} = require("./apple-allocation-policy");
function validateAppleSource({source, cohort, gate, policyData, aiPolicy, reportKey, productId, now, forNewAllocation}) {
  const policy = allocationPolicy(policyData);
  if (source?.schemaVersion !== 1 || source.currency !== "EUR" || source.status !== "approved" || source.reportKey !== reportKey ||
      !/^[a-f0-9]{64}$/.test(source.contentHash || "") ||
      source.policyHash !== fingerprint(policy) || source.aiPolicyHash !== aiPolicyFingerprint(aiPolicy) || !policy.productIds.includes(productId) ||
      gate?.schemaVersion !== 1 || gate.status !== "unallocated" || gate.reportKey !== reportKey || gate.contentHash !== source.contentHash ||
      !Number.isSafeInteger(gate.revision) || gate.revision <= 0 || gate.revision !== source.gateRevision ||
      cohort?.schemaVersion !== 1 || cohort.reportKey !== reportKey || cohort.productId !== productId || cohort.currency !== "EUR" || cohort.contentHash !== source.contentHash ||
      !integer(source.reportNetEurMicros) || !integer(source.limitEurMicros) || !integer(source.allocatedNetEurMicros) ||
      source.limitEurMicros > source.reportNetEurMicros - policy.reportReserveEurMicros || source.limitEurMicros > policy.maxReportAllocationEurMicros ||
      source.allocatedNetEurMicros > source.limitEurMicros || !integer(source.allocationCount) || source.allocationCount > policy.maxAllocations ||
      !integer(cohort.limitEurMicros) || !integer(cohort.allocatedNetEurMicros) || cohort.allocatedNetEurMicros > cohort.limitEurMicros ||
      !Number.isSafeInteger(source.validUntilMillis) || source.validUntilMillis <= 0 ||
      forNewAllocation && now >= source.validUntilMillis) throw Error("apple_allocation_source_unavailable");
  return policy;
}
const refsForSource = (db, reportKey, productId) => ({
  source: db.doc(`appleNetAllocationReports/${reportKey}`),
  cohort: db.doc(`appleNetAllocationCohorts/${cohortKey(reportKey, productId)}`),
  gate: db.doc(`storeProceedsReportGates/${reportKey}`), policy: db.doc("adminConfig/appleNetAllocationPolicy"),
});
module.exports = {validateAppleSource, refsForSource};
