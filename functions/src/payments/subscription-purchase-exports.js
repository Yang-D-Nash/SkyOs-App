"use strict";
const {createSubscriptionPurchaseGate} = require("./subscription-purchase-gate");
const {createSubscriptionPurchaseRecovery} = require("./subscription-purchase-recovery");

function createSubscriptionPurchaseHandlers(deps) {
  const gate = createSubscriptionPurchaseGate(deps);
  const inspect = createSubscriptionPurchaseRecovery(deps);
  async function handle(request) {
    const uid = request.auth?.uid;
    if (!uid) throw new deps.HttpsError("unauthenticated", "Anmeldung erforderlich.");
    const data = request.data || {};
    if (data.accountID !== uid) throw new deps.HttpsError("failed-precondition", "Kontowechsel: Kaufstart abgebrochen. Status prüfen.");
    if (data.action === "reserve") return gate.reserve({uid, requestID: data.requestID, provider: data.provider,
      plan: data.plan, period: data.period, productID: data.productID});
    if (data.action === "cancel") return gate.cancel({uid, requestID: data.requestID});
    if (data.action === "inspect") return inspect(uid);
    throw new deps.HttpsError("invalid-argument", "Unbekannte Kaufaktion.");
  }
  return {gate, handle};
}
module.exports = {createSubscriptionPurchaseHandlers};
