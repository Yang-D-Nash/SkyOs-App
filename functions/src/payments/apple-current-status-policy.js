"use strict";
const {applePaidPeriod} = require("./paid-ai-store-receipt");
const {appleCurrentProof} = require("./apple-current-proof");
const text = value => typeof value === "string" ? value.trim() : "";
const positive = value => Number.isSafeInteger(value) && value > 0 && value <= 253402300799000;
const reject = reason => {const error = new Error(reason); error.reason = reason; throw error;};
function appleStatusRows(response, {environment, bundleId, appAppleId}) {
  if (!["Production", "Sandbox"].includes(environment) || !text(bundleId) || !Number.isSafeInteger(appAppleId) || appAppleId <= 0 ||
      !response || response.environment !== environment || response.bundleId !== bundleId ||
      (environment === "Production" && response.appAppleId !== appAppleId) ||
      (response.appAppleId != null && response.appAppleId !== appAppleId)) reject("apple_response_identity_mismatch");
  if (!Array.isArray(response.data) || !response.data.length || response.data.length > 16) reject("apple_status_groups_invalid");
  const result = [], groups = new Set(); let bytes = 0;
  for (const group of response.data) {
    const groupID = text(group.subscriptionGroupIdentifier);
    if (!groupID || groupID.length > 200 || groups.has(groupID) || !Array.isArray(group.lastTransactions) ||
        !group.lastTransactions.length || result.length+group.lastTransactions.length > 16) reject("apple_status_rows_invalid");
    groups.add(groupID);
    for (const row of group.lastTransactions) {
      if (![1, 2, 3, 4, 5].includes(row.status) || !text(row.originalTransactionId)) reject("apple_status_unknown");
      for (const key of ["signedTransactionInfo", "signedRenewalInfo"]) {
        if (typeof row[key] !== "string" || !row[key] || Buffer.byteLength(row[key], "utf8") > 16384) reject("apple_status_jws_invalid");
        bytes += Buffer.byteLength(row[key], "utf8");
        if (bytes > 512000) reject("apple_status_jws_limit");
      }
      result.push({groupID, row});
    }
  }
  return result;
}
function resolveAppleCurrentStatus({uid, entries, expectedToken, productIdToPlan, environment, bundleId, requestedAt, checkedAt}) {
  if (!/^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/.test(expectedToken || "")) reject("apple_account_token_invalid");
  const relevantGroups = new Set(entries.filter(e => productIdToPlan[e.transaction?.productId]).map(e => e.groupID));
  if (relevantGroups.size !== 1) reject("apple_current_subscription_ambiguous");
  const candidates = [], identities = new Set();
  for (const e of entries.filter(value => relevantGroups.has(value.groupID))) {
    const t = e.transaction, r = e.renewal, plan = productIdToPlan[t?.productId];
    if (!["creator", "studio"].includes(plan)) reject("apple_current_product_unmapped");
    if (!t || !r || t.bundleId !== bundleId || t.environment !== environment || r.environment !== environment ||
        text(t.appAccountToken).toLowerCase() !== expectedToken ||
        (r.appAccountToken != null && text(r.appAccountToken).toLowerCase() !== expectedToken) ||
        !text(t.transactionId) || !text(t.originalTransactionId) || t.originalTransactionId !== e.row.originalTransactionId ||
        r.originalTransactionId !== t.originalTransactionId || r.productId !== t.productId ||
        t.subscriptionGroupIdentifier !== e.groupID || (t.type != null && t.type !== "Auto-Renewable Subscription"))
      reject("apple_current_receipt_binding_mismatch");
    if (identities.has(t.originalTransactionId)) reject("apple_current_lineage_duplicate");
    identities.add(t.originalTransactionId);
    if (![t.purchaseDate, t.expiresDate, t.signedDate, r.signedDate].every(positive) || t.purchaseDate > checkedAt ||
        t.expiresDate <= t.purchaseDate || t.signedDate > checkedAt+300000 || r.signedDate > checkedAt+300000 ||
        ![0, 1].includes(r.autoRenewStatus) || (t.quantity != null && t.quantity !== 1)) reject("apple_current_period_invalid");
    if (t.isUpgraded === true) continue;
    let code = e.row.status, endMillis = t.expiresDate;
    if (t.revocationDate != null) {
      if (!positive(t.revocationDate) || t.revocationDate > checkedAt+300000) reject("apple_revocation_invalid");
      code = 5; // A signed revocation cannot be hidden by an active envelope status.
    } else if (code === 5) reject("apple_revocation_evidence_missing");
    if (code === 1 && endMillis <= checkedAt) code = 2; // Time passage cannot create extra paid service.
    if ([2, 3].includes(code) && endMillis > checkedAt) reject("apple_current_status_period_conflict");
    if (code === 4) {
      if (!positive(r.gracePeriodExpiresDate) || r.gracePeriodExpiresDate < t.expiresDate || r.isInBillingRetryPeriod !== true)
        reject("apple_grace_evidence_missing");
      if (r.gracePeriodExpiresDate <= checkedAt) code = 3;
      else endMillis = r.gracePeriodExpiresDate;
    }
    candidates.push({t, r, plan, code, reportedCode: e.row.status, endMillis});
  }
  candidates.sort((a, b) => b.t.purchaseDate-a.t.purchaseDate);
  const chosen = candidates[0];
  if (!chosen || (candidates[1] && chosen.t.purchaseDate === candidates[1].t.purchaseDate)) reject("apple_current_subscription_ambiguous");
  const {t, r, plan, code, reportedCode, endMillis} = chosen;
  const state = {provider: "app_store", sourcePlatform: "ios", status: {1: "active", 2: "expired", 3: "past_due", 4: "active", 5: "canceled"}[code],
    plan, productId: t.productId, transactionId: t.transactionId, originalTransactionId: t.originalTransactionId, environment,
    signedAtEpochMillis: t.signedDate, currentPeriodStartEpochSeconds: Math.floor(t.purchaseDate/1000),
    currentPeriodEndEpochSeconds: Math.floor(endMillis/1000), cancelAtPeriodEnd: r.autoRenewStatus === 0,
    paidAiPeriod: code === 1 ? applePaidPeriod({environment, payload: t}) : null};
  state.currentStatusProof = appleCurrentProof(state, {accountID: uid, statusCode: code, reportedStatusCode: reportedCode, requestedAt, checkedAt,
    renewalSignedAt: r.signedDate, paidPeriodEnd: Math.floor(t.expiresDate/1000)});
  return state;
}
module.exports = {appleStatusRows, resolveAppleCurrentStatus};
