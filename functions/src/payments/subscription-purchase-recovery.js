"use strict";
// Authenticated read-only projection. Never expires/releases a purchase or grants access.
function createSubscriptionPurchaseRecovery({db, HttpsError, readLifecycle}) {
  return async function inspect(uid) {
    return db.runTransaction(async tx => {
      await readLifecycle(tx, db, uid);
      const user = await tx.get(db.collection("users").doc(uid));
      const gate = await tx.get(db.collection("aiSubscriptionPurchaseGates").doc(uid));
      if (!user.exists) throw new HttpsError("not-found", "Kontoprofil fehlt.");
      if (!gate.exists) return {accountID: uid, admission: null};
      const value = gate.data();
      if (!["reserved", "confirmed", "canceled"].includes(value.status) ||
        !["app_store", "play_store", "stripe"].includes(value.provider) ||
        !["creator", "studio"].includes(value.plan) || !["monthly", "yearly"].includes(value.period) ||
        typeof value.productID !== "string" || !value.productID || typeof value.requestID !== "string" || !value.requestID) {
        throw new HttpsError("failed-precondition", "Offener Kaufvorgang ist nicht eindeutig. Bitte Support prüfen lassen; keine zweite Zahlung starten.");
      }
      return {accountID: uid, admission: {status: value.status, provider: value.provider,
        productID: value.productID, requestID: value.requestID, plan: value.plan, period: value.period}};
    });
  };
}
module.exports = {createSubscriptionPurchaseRecovery};
