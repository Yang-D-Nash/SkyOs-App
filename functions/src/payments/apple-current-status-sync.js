"use strict";
const {appleStatusRows, resolveAppleCurrentStatus} = require("./apple-current-status-policy");
const text = value => typeof value === "string" ? value.trim() : "";
// A missing trusted reader is a closed release gate, NEVER permission to trust the old client receipt.
function createAppleCurrentStatusSync({readStatus, verifyPayload, appAccountToken, now = Date.now,
  allowSandbox = false, timeoutMillis = 12000, errorFactory = (code, reason) => Object.assign(new Error(reason), {code, reason})}) {
  if (!Number.isInteger(timeoutMillis) || timeoutMillis < 1 || timeoutMillis > 12000) throw Error("apple_status_timeout_invalid");
  return {resolve: async ({uid, decodedTransactions, previous = {}, productIdToPlan, bundleId, appAppleId}) => {
    const fail = (reason, code = "failed-precondition") => {throw errorFactory(code, reason);};
    const candidates = (decodedTransactions || []).map(entry => ({environment: entry.environment,
      originalTransactionId: text(entry.payload?.originalTransactionId)}));
    if (previous.provider === "app_store") candidates.unshift({environment: previous.environment, originalTransactionId: text(previous.originalTransactionId)});
    if (!candidates.length) return {status: "inactive"};
    if (candidates.some(c => !/^[A-Za-z0-9_-]{1,200}$/.test(c.originalTransactionId)) ||
        new Set(candidates.map(c => c.environment)).size !== 1) fail("apple_status_anchor_invalid");
    const anchor = candidates[0];
    if (!["Production", "Sandbox"].includes(anchor.environment) || (anchor.environment === "Sandbox" && allowSandbox !== true)) fail("apple_status_environment_not_approved");
    if (typeof readStatus !== "function") fail("apple_current_service_unavailable", "unavailable");
    const requestedAt = now(), controller = new AbortController(); let timer;
    const work = async () => {
      const response = await readStatus({...anchor, bundleId, appAppleId, signal: controller.signal});
      if (controller.signal.aborted) throw Object.assign(new Error("apple_current_status_timeout"), {reason: "apple_current_status_timeout"});
      const rows = appleStatusRows(response, {...anchor, bundleId, appAppleId}), entries = [];
      for (const item of rows) {
        if (controller.signal.aborted) throw Object.assign(new Error("apple_current_status_timeout"), {reason: "apple_current_status_timeout"});
        const scope = {environment: anchor.environment, bundleId, appAppleId};
        const transaction = await verifyPayload({...scope, kind: "transaction", signedPayload: item.row.signedTransactionInfo});
        const renewal = await verifyPayload({...scope, kind: "renewal", signedPayload: item.row.signedRenewalInfo});
        entries.push({...item, transaction, renewal});
      }
      return resolveAppleCurrentStatus({uid, entries, environment: anchor.environment, bundleId, productIdToPlan,
        expectedToken: appAccountToken(uid).toLowerCase(), requestedAt, checkedAt: now()});
    };
    try {
      return await Promise.race([work(), new Promise((_, reject) => {
        timer = setTimeout(() => {controller.abort(); reject(Object.assign(new Error("apple_current_status_timeout"),
          {reason: "apple_current_status_timeout"}));}, timeoutMillis);
      })]);
    } catch (error) {
      const reason = /^apple_[a-z0-9_]{1,100}$/.test(error?.reason || "") ? error.reason : "apple_current_status_verification_failed";
      fail(reason, /timeout|http_|transport|credentials/.test(reason) ? "unavailable" : "failed-precondition");
    } finally {clearTimeout(timer); controller.abort();}
  }};
}
module.exports = {createAppleCurrentStatusSync};
