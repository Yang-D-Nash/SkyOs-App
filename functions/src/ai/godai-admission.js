"use strict";

const {hash} = require("../security/paid-ai-period");
const {preparePaidAiReservation} = require("../security/paid-ai-reservation");
const {godaiPlan} = require("../security/godai-plan");
const {chooseRoute, nextQuota, proEnabled, productionEnabled} = require("./godai-policy");

const fail = reason => ({allowed: false, reason});
// Process-local, single-use capability. Only the successful Firestore transaction's
// return value reaches dispatch. Never trust a client flag or a serialized ticket.
const tickets = new WeakMap();
function consumeAdmission(uid, usage) {
  const record = tickets.get(usage?.godaiTicket);
  if (!record || record.uid !== uid || record.requestId !== usage.requestId ||
      record.alias !== usage.model || record.provider !== usage.provider) return false;
  return tickets.delete(usage.godaiTicket);
}

// Called in the SAME transaction as credits, global burn and the existing daily counters.
// Never grant another model call for a replay, even across day/month/plan boundaries.
async function prepareGodaiAdmission({transaction, firestore, uid, route, request, now,
  readAccountWriteLifecycle, recordAccountWriteLifecycle, env = process.env}) {
  if (!productionEnabled(env) || !["text", "agent"].includes(request.kind) ||
      typeof request.requestId !== "string" || !/^[a-f0-9]{64}$/.test(request.requestId) ||
      request.estimateCurrency !== "EUR" || !Number.isSafeInteger(request.weight) || request.weight < 1 ||
      !Number.isSafeInteger(request.estimatedUnitMicros) || !route?.allowed)
    return fail("godai_invalid");
  const userRef = firestore.doc(`users/${uid}`);
  const month = new Date(now).toISOString().slice(0, 7);
  const monthRef = userRef.collection("godaiMonths").doc(month);
  const rateRef = userRef.collection("godaiRate").doc("text");
  const admissionRef = firestore.doc(`aiRequestAdmissions/${hash(uid + ":" + request.requestId)}`);
  const barrier = await readAccountWriteLifecycle(transaction, firestore, uid);
  const [user, entitlement, current, rate, prior] = await transaction.getAll(userRef,
    userRef.collection("entitlements").doc("ai"), monthRef, rateRef, admissionRef);
  if (prior.exists) return fail("paid_request_already_reserved");
  if (user.data()?.aiAccessEnabled !== true || user.data()?.aiConsentGiven !== true)
    return fail("funding_account_unavailable");
  const state = entitlement.data();
  const tier = godaiPlan(state, now);
  const confirmed = chooseRoute(tier, request.model);
  if (!confirmed.allowed || tier !== route.tier || confirmed.alias !== route.alias ||
      request.provider !== confirmed.provider || request.estimatedUnitMicros < confirmed.reserve ||
      (tier === "pro" && request.expectedPlan !== state.plan))
    return fail("paid_entitlement_changed");
  if (rate.exists && !Array.isArray(rate.data()?.recent)) return fail("godai_invalid");
  const revenueFunded = confirmed.alias === "pro-model";
  let paid;
  if (revenueFunded) {
    if (tier !== "pro" || !proEnabled(env)) return fail("paid_policy_not_enabled");
    paid = await preparePaidAiReservation({transaction, firestore, uid, request, now,
      enabled: true, requireFunding: true});
    if (!paid.allowed) return paid;
    if (paid.reservation?.schemaVersion !== 2 || paid.reservation.currency !== "EUR" ||
        paid.reservation.reservedEurMicros < request.estimatedUnitMicros * request.weight)
      return fail("paid_funding_invalid");
  } else if (confirmed.alias !== "free-model" || request.estimatedUnitMicros !== 0) {
    return fail("godai_invalid");
  }
  const amount = revenueFunded ? paid.reservation.reservedEurMicros : 0;
  // An unfunded subscription is not an entitlement to higher FreeLLMAPI limits.
  const quota = nextQuota({previous: current.data(), recent: rate.data()?.recent,
    tier: revenueFunded ? "pro" : "free", alias: request.model, amount, now});
  if (!quota.allowed) return quota;
  if (paid) {
    // Expose an action count, not the private net receipt or the seller's reserve.
    quota.remaining = Math.min(quota.remaining, Math.floor(paid.remainingUnits / request.weight),
      Math.floor(paid.remainingEurMicros / amount));
  }
  return {allowed: true, revenueFunded, quota, commit() {
    if (paid) paid.commit();
    else recordAccountWriteLifecycle(transaction, barrier);
    transaction.set(monthRef, quota.month);
    transaction.set(rateRef, {recent: quota.recent});
    transaction.create(admissionRef, {schemaVersion: 2, state: "reserved", createdAtMillis: now,
      uidHash: hash(uid), requestHash: hash(request.requestId), pool: revenueFunded ? "paid" : "free",
      tier, alias: route.alias, currency: "EUR", reservedEurMicros: amount});
    const ticket = Object.freeze({});
    tickets.set(ticket, {uid, requestId: request.requestId, alias: confirmed.alias, provider: confirmed.provider});
    return ticket;
  }};
}

module.exports = {prepareGodaiAdmission, consumeAdmission};
