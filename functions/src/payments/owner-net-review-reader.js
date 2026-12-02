"use strict";
const {readAllocationOwner} = require("./apple-allocation-access");
const {cohortKey, reportPeriodKeys} = require("./apple-allocation-policy");
const {projectOwnerNetReview} = require("./owner-net-review-projection");
async function readOwnerNetReports(deps, actorUid) {
  return deps.db.runTransaction(async transaction => {
    await readAllocationOwner({...deps, transaction, uid: actorUid});
    const query = deps.db.collection("storeProceedsReports").orderBy("receivedAtMillis", "desc").limit(10)
      .select("reportKey", "scope", "status");
    const rows = await transaction.get(query);
    return {schemaVersion: 1, status: "available", limitedTo: 10, reports: rows.docs.map(d => ({reportKey: d.id,
      reportMonth: /^20\d{2}-(0[1-9]|1[0-2])$/.test(d.data().scope?.reportDate || "") ? d.data().scope.reportDate : "unknown",
      status: ["unallocated_requires_review", "changed_requires_review"].includes(d.data().status) ? d.data().status : "unknown"}))};
  });
}
async function readOwnerNetReport(deps, actorUid, reportKey) {
  if (!/^[a-f0-9]{64}$/.test(reportKey || "")) throw Error("owner_net_report_invalid");
  return deps.db.runTransaction(async transaction => {
    await readAllocationOwner({...deps, transaction, uid: actorUid});
    const [report, gate, source, config, ai] = await transaction.getAll(deps.db.doc(`storeProceedsReports/${reportKey}`),
      deps.db.doc(`storeProceedsReportGates/${reportKey}`), deps.db.doc(`appleNetAllocationReports/${reportKey}`),
      deps.db.doc("adminConfig/appleNetAllocationPolicy"), deps.db.doc("adminConfig/aiPaidPolicy"));
    if (!report.exists || report.data().reportKey !== reportKey) throw Error("owner_net_report_missing");
    const ids = Array.isArray(config.data()?.productIds) && config.data().productIds.length <= 16 ? config.data().productIds.filter(p => typeof p === "string") : [];
    const cohortRows = ids.length ? await transaction.getAll(...ids.map(id => deps.db.doc(`appleNetAllocationCohorts/${cohortKey(reportKey, id)}`))) : [];
    let fiscalClaimed = false;
    if (!source.exists) {
      try {
        const rows = await transaction.getAll(...reportPeriodKeys(report.data()).map(id => deps.db.doc(`appleNetAllocationPeriodClaims/${id}`)));
        fiscalClaimed = rows.some(d => d.exists);
      } catch (error) {
        if (error.message !== "apple_allocation_period_claim_limit" && !(error instanceof TypeError)) throw error;
        fiscalClaimed = true;
      }
    }
    return projectOwnerNetReview({report: report.data(), gate: gate.data(), source: source.data(),
      cohorts: Object.fromEntries(ids.map((id, i) => [id, cohortRows[i].data()])), policyData: config.data(), aiPolicy: ai.data(),
      now: (deps.now || Date.now)(), fiscalClaimed});
  });
}
module.exports = {readOwnerNetReports, readOwnerNetReport};
