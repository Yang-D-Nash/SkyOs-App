"use strict";
const {hash} = require("./store-net-values");
function netImportReason(error) {
  if ([401, 403].includes(error?.status) || ["apple_finance_http_401", "apple_finance_http_403", "apple_finance_credentials_missing", "apple_finance_credentials_unavailable"].includes(error?.message)) return "net_provider_access_unavailable";
  if (error?.message === "apple_finance_http_404") return "net_report_unavailable";
  if (["net_currency_or_amount_unverified", "net_proceeds_unverified", "net_time_unverified"].includes(error?.message)) return "net_amount_currency_or_time_unverified";
  if (["net_order_binding_invalid", "net_funded_period_changed", "funding_entitlement_changed"].includes(error?.message)) return "net_purchase_binding_changed";
  return "store_net_import_unresolved";
}
function createNetImportLedger({db, now = Date.now, dailyApiLimit}) {
  if (!Number.isSafeInteger(dailyApiLimit) || dailyApiLimit < 2 || dailyApiLimit > 60) throw Error("net_import_api_limit_required");
  return {
    async claim({requestId, provider, targetKey, apiCalls}) {
      if (typeof requestId !== "string" || !/^[a-zA-Z0-9_.:-]{1,120}$/.test(requestId) || !["app_store", "play_store"].includes(provider) ||
          typeof targetKey !== "string" || !targetKey || targetKey.length > 400 || ![1, 2].includes(apiCalls)) throw Error("net_import_request_invalid");
      const at = now(), day = new Date(at).toISOString().slice(0, 10);
      const ref = db.doc(`storeNetImportAttempts/${hash(`${provider}:${requestId}`)}`), budget = db.doc(`storeNetImportBudgets/${day}`);
      return db.runTransaction(async tx => {
        const [prior, allowance] = await tx.getAll(ref, budget);
        if (prior.exists) {
          if (prior.data().targetHash !== hash(targetKey)) throw Error("net_import_request_reused");
          return null; // Never infer success or auto-retry an interrupted process.
        }
        const used = allowance.exists ? allowance.data().reservedApiCalls : 0;
        if (allowance.exists && (allowance.data().schemaVersion !== 1 || allowance.data().day !== day || allowance.data().configuredLimit !== dailyApiLimit) ||
            !Number.isSafeInteger(used) || used < 0 || used + apiCalls > dailyApiLimit) throw Error("net_import_api_allowance_exhausted_or_invalid");
        tx.create(ref, {schemaVersion: 1, provider, targetHash: hash(targetKey), status: "reserved", admittedAtMillis: at});
        tx.set(budget, {schemaVersion: 1, day, reservedApiCalls: used + apiCalls, configuredLimit: dailyApiLimit});
        return ref;
      });
    },
    async finish(ref, status, reason = "store_net_import_unresolved") {
      if (!["completed", "review_required"].includes(status)) throw Error("net_import_status_invalid");
      if (!["store_net_import_unresolved", "net_provider_access_unavailable", "net_report_unavailable", "net_amount_currency_or_time_unverified", "net_purchase_binding_changed"].includes(reason)) throw Error("net_import_reason_invalid");
      await db.runTransaction(async tx => {
      const row = await tx.get(ref);
      if (!row.exists || row.data().status !== "reserved") throw Error("net_import_attempt_changed");
      tx.update(ref, {status, ...(status === "review_required" ? {reason} : {}), finishedAtMillis: now()});
      if (status === "review_required") tx.set(db.doc(`aiSubscriptionReview/net_import_${ref.id}`), {
        provider: row.data().provider, eventType: "store_net_import", status: "review_required",
        reason, providerEventId: ref.id, receivedAtEpochMillis: now(),
      });
    }); },
  };
}
module.exports = {createNetImportLedger, netImportReason};
