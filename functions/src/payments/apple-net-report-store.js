"use strict";
const {isDeepStrictEqual} = require("node:util");
const {hash} = require("./store-net-values");
const {fingerprint} = require("./apple-allocation-policy");
function createAppleNetReportStore({db, now = Date.now}) {
  return async report => {
    if (report?.fundingAllowed !== false || report.customerAttribution !== "unresolved" || report.source !== "apple_financial_report" ||
        !/^[a-f0-9]{64}$/.test(report.reportKey || "") || !/^[a-f0-9]{64}$/.test(report.contentHash || "") ||
        Buffer.byteLength(JSON.stringify(report), "utf8") > 512 * 1024) throw Error("apple_report_store_invalid");
    return db.runTransaction(async tx => {
      const ref = db.doc(`storeProceedsReports/${report.reportKey}`), review = db.doc(`aiSubscriptionReview/apple_net_${report.reportKey}`);
      const previous = await tx.get(ref);
      if (previous.exists && previous.data().contentHash === report.contentHash && isDeepStrictEqual(previous.data().scopedProductIds, report.scopedProductIds))
        return {status: "duplicate_report", credited: false};
      const gateRef = db.doc(`storeProceedsReportGates/${report.reportKey}`), gate = await tx.get(gateRef);
      const versionRef = db.doc(`storeProceedsReportVersions/${report.reportKey}_${report.contentHash}_${hash(JSON.stringify(report.scopedProductIds))}`);
      const version = await tx.get(versionRef);
      if (!version.exists) tx.create(versionRef, {...report, receivedAtMillis: now()});
      if (!previous.exists) tx.create(gateRef, {schemaVersion: 1, reportKey: report.reportKey, contentHash: report.contentHash,
        productScopeHash: fingerprint(report.scopedProductIds), revision: 1, status: "unallocated"});
      else if (gate.exists) tx.update(gateRef, {status: "review_required", contentHash: report.contentHash,
        revision: Number.isSafeInteger(gate.data().revision) ? gate.data().revision + 1 : null});
      else tx.create(gateRef, {schemaVersion: 1, reportKey: report.reportKey, contentHash: report.contentHash, revision: null, status: "review_required"});
      if (previous.exists) tx.update(ref, {status: "changed_requires_review", changedContentHash: report.contentHash, updatedAtMillis: now()});
      else tx.create(ref, {...report, status: "unallocated_requires_review", receivedAtMillis: now()});
      tx.set(review, {provider: "app_store", eventType: "apple_net_financial_report", status: "review_required",
        reason: previous.exists ? "apple_financial_report_changed" : "apple_customer_attribution_missing",
        providerEventId: report.reportKey, receivedAtEpochMillis: now()});
      return {status: previous.exists ? "changed_requires_review" : "unallocated_requires_review", credited: false};
    });
  };
}
module.exports = {createAppleNetReportStore};
