"use strict";
const {parseAppleFinanceReport, validateAppleReportTarget} = require("./apple-finance-report");
const {createNetImportLedger, netImportReason} = require("./store-net-import-ledger");
function createAppleNetImporter({enabled = false, db, fetchReport, stageReport, allowedProductIds, dailyApiLimit, now = Date.now}) {
  if (enabled !== true) return async () => ({status: "disabled", credited: false});
  const ledger = createNetImportLedger({db, dailyApiLimit, now});
  return async ({target, requestId}) => {
    const scope = validateAppleReportTarget(target);
    // Validate product scope before credentials/network, including empty allowlists.
    if (!Array.isArray(allowedProductIds) || !allowedProductIds.length || allowedProductIds.length > 16 ||
        allowedProductIds.some(p => typeof p !== "string" || !p || p.length > 200)) throw Error("apple_report_products_missing");
    const attempt = await ledger.claim({requestId, provider: "app_store", targetKey: JSON.stringify(scope), apiCalls: 1});
    if (!attempt) return {status: "already_admitted", credited: false};
    try {
      const text = await fetchReport(scope);
      const report = parseAppleFinanceReport({text, target: scope, allowedProductIds});
      const result = await stageReport(report);
      await ledger.finish(attempt, "completed");
      return result; // No funding-recorder dependency: aggregate Apple rows never become account credits here.
    } catch (error) {
      const reason = netImportReason(error);
      await ledger.finish(attempt, "review_required", reason);
      return {status: "review_required", reason, credited: false};
    }
  };
}
module.exports = {createAppleNetImporter};
