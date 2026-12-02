"use strict";
const {hash} = require("./paid-ai-period");
const {preparePaidAiReservation} = require("./paid-ai-reservation");
const {prepareTextRouteReservation, MODEL, RESERVATION_EUR_MICROS} = require("./vertex-text-route");
const fail = reason => ({allowed: false, reason});
const paidPlan = plan => ["creator", "studio"].includes(plan);
function selectFundingPool({enabled, role, plan}) {
  if (enabled !== true) return "legacy";
  return !["owner", "admin"].includes(role) && paidPlan(plan) ? "paid" : "operator";
}
async function prepareAiFundingAdmission({transaction, firestore, uid, expectedRole, expectedPlan, request,
  boundedTextRoute = false, fundingEnabled = false, paidPolicyEnabled = false, now,
  resolveRole, readAccountWriteLifecycle, recordAccountWriteLifecycle}) {
  fundingEnabled = fundingEnabled === true; paidPolicyEnabled = paidPolicyEnabled === true;
  const legacyPaid = paidPolicyEnabled && !["owner", "admin"].includes(expectedRole) && paidPlan(expectedPlan);
  if (!fundingEnabled && !boundedTextRoute) return preparePaidAiReservation({transaction, firestore, uid, request,
    enabled: legacyPaid, now});
  if (typeof request.requestId !== "string" || !/^[a-zA-Z0-9_.:-]{1,120}$/.test(request.requestId)) return fail("paid_request_invalid");
  const barrier = await readAccountWriteLifecycle(transaction, firestore, uid);
  const root = firestore.doc(`users/${uid}`), user = await transaction.get(root);
  if (!user.exists || user.data().aiAccessEnabled === false) return fail("funding_account_unavailable");
  const role = resolveRole(user.data().role, user.data().isAdmin === true, user.data().email);
  if (role !== expectedRole || !["owner", "admin", "subadmin", "user"].includes(role)) return fail("funding_account_changed");
  const canonical = await transaction.get(root.collection("entitlements").doc("ai"));
  const state = canonical.data() || {};
  if ((state.plan || null) !== (expectedPlan || null)) return fail("paid_entitlement_changed");
  const pool = selectFundingPool({enabled: fundingEnabled, role, plan: state.plan});
  if (fundingEnabled && pool === "operator" && !["owner", "admin"].includes(role) &&
      (state.status !== "inactive" || state.plan || user.data().aiSubscriptionPlan)) return fail("funding_state_unresolved");
  if (boundedTextRoute && (request.kind !== "text" || request.provider !== "google_vertex" || request.model !== MODEL ||
      request.estimateCurrency !== "EUR" || !Number.isSafeInteger(request.estimatedUnitMicros) || request.estimatedUnitMicros < RESERVATION_EUR_MICROS))
    return fail("funding_route_unpriced");
  if (fundingEnabled && pool === "operator" && !boundedTextRoute) return fail("funding_route_unpriced");
  if (pool === "paid" && !paidPolicyEnabled) return fail("paid_policy_not_enabled");
  const admissionRef = firestore.doc(`aiRequestAdmissions/${hash(`${uid}:${request.requestId}`)}`);
  const prior = await transaction.get(admissionRef);
  if (prior.exists) return fail("paid_request_already_reserved");
  const paid = await preparePaidAiReservation({transaction, firestore, uid, request,
    enabled: pool === "paid" || pool === "legacy" && legacyPaid, requireFunding: pool === "paid", now});
  if (!paid.allowed) return paid;
  let operator;
  if (boundedTextRoute && pool !== "paid") {
    try {
      operator = await prepareTextRouteReservation({transaction, firestore, uid, requestId: request.requestId, now,
        readAccountWriteLifecycle, recordAccountWriteLifecycle});
    } catch (error) { if (error.reason) return fail(error.reason); throw error; }
  }
  return {allowed: true, pool, revenueFunded: pool === "paid", remainingEurMicros: paid.remainingEurMicros ?? operator?.remainingEurMicros,
    commit() {
      paid.commit(); operator?.commit(); recordAccountWriteLifecycle(transaction, barrier);
      transaction.create(admissionRef, {schemaVersion: 1, pool, currency: "EUR", requestHash: hash(request.requestId),
        uidHash: hash(uid), createdAtMillis: now, state: "reserved"});
    }};
}
module.exports = {prepareAiFundingAdmission, selectFundingPool};
