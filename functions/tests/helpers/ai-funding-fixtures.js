"use strict";
const {fixture, NOW} = require("./paid-ai-allocation-fixtures");
const {memoryFirestore} = require("./chat-memory-firestore");
const {MODEL, RESERVATION_EUR_MICROS} = require("../../src/security/vertex-text-route");
function fundingFixture(options = {}) {
  const f = fixture(options), product = f.policy.plans[f.entitlement.plan].products[0];
  product.refundReserveEurMicros = 250000;
  f.policy.plans[f.entitlement.plan].routes[0].model = MODEL;
  f.policy.plans[f.entitlement.plan].routes[0].minimumReservationEurMicros = RESERVATION_EUR_MICROS;
  f.request.model = MODEL; f.request.estimatedUnitMicros = RESERVATION_EUR_MICROS;
  f.proof = {schemaVersion: 1, source: f.entitlement.provider === "app_store" ? "apple_financial_report" : "google_reconciled_proceeds",
    provider: f.entitlement.provider, currency: "EUR", status: "reconciled", productId: f.entitlement.productId,
    purchaseReference: f.entitlement.purchaseReference, netEurMicros: product.netRevenueFloorEurMicros,
    observedAtMillis: NOW - 1, evidenceId: "fake-report-line-1"};
  return f;
}
function memory(initial) {
  const db = memoryFirestore(initial), original = db.runTransaction;
  db.doc = path => db.collection(path.split("/").slice(0, -1).join("/")).doc(path.split("/").at(-1));
  db.runTransaction = action => original(tx => { tx.getAll = (...refs) => Promise.all(refs.map(r => tx.get(r))); return action(tx); });
  return db;
}
function initial(f) { return {"users/A": {role: "user", aiAccessEnabled: true}, "users/A/entitlements/ai": f.entitlement,
  "adminConfig/aiPaidPolicy": f.policy, "users/team": {role: "admin", aiAccessEnabled: true},
  "users/team/entitlements/ai": {status: "inactive"}, "users/free": {role: "user", aiAccessEnabled: true},
  "users/free/entitlements/ai": {status: "inactive"}}; }
function ports(db) { return {resolveRole: role => role,
  readAccountWriteLifecycle: async (tx, firestore, uid) => {
    const ref = firestore.doc(`accountCommerceLifecycle/${uid}`), snapshot = await tx.get(ref);
    if (snapshot.exists && snapshot.data().status !== "active") throw Error("account_lifecycle_blocked");
    return ref;
  }, recordAccountWriteLifecycle: (tx, ref) => tx.set(ref, {status: "active"})}; }
module.exports = {fundingFixture, memory, initial, ports, NOW};
