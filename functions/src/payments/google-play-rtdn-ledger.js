"use strict";
const {randomUUID} = require("node:crypto");
const {PlayReviewError} = require("./google-play-state");
const EVENTS = "googlePlayRtdnEvents", TOKENS = "googlePlayRtdnTokens", BUDGETS = "googlePlayRtdnBudgets";
function createRtdnLedger({db, timestamp, now = Date.now, dailyApiLimit = 60, maxAttempts = 3}) {
  const refs = e => ({event: db.collection(EVENTS).doc(e.eventID), token: db.collection(TOKENS).doc(e.tokenID)});
  const owned = (data, lease) => data?.fence === lease.fence && data.leaseUntilMs > now();
  function review(tx, e, reason) {
    tx.set(db.collection("aiSubscriptionReview").doc(`play_rtdn_${e.eventID}`), {
      provider: "play_store", eventType: "google_play_rtdn", providerEventId: e.eventID,
      purchaseTokenHash: e.tokenID, reason, status: "review_required", receivedAt: timestamp(),
      resolvedUid: e.verifiedUID || null, purchaseReference: typeof e.verifiedOrder === "string" ? e.verifiedOrder.slice(0, 160) : null,
    });
  }
  async function claim(e) {
    const r = refs(e), day = new Date(now()).toISOString().slice(0, 10), budget = db.collection(BUDGETS).doc(day);
    return db.runTransaction(async tx => {
      const event = await tx.get(r.event), token = await tx.get(r.token), allowance = await tx.get(budget);
      const prior = event.data() || {}, lock = token.data() || {};
      if (["done", "review"].includes(prior.status)) return null;
      if (token.exists && !((lock.fence === null && lock.leaseUntilMs === 0) ||
        (typeof lock.fence === "string" && /^[a-f0-9-]{36}$/.test(lock.fence) && Number.isSafeInteger(lock.leaseUntilMs) &&
          lock.leaseUntilMs > 0 && lock.leaseUntilMs <= now() + 360_000))) {
        tx.set(r.event, {status: "review", reason: "token_lease_invalid", attempts: 0, tokenHash: e.tokenID, updatedAt: timestamp()});
        review(tx, e, "token_lease_invalid"); return null;
      }
      if (lock.fence && lock.leaseUntilMs > now()) throw new Error("rtdn_busy");
      const attempts = event.exists ? prior.attempts : 0, reserved = allowance.exists ? allowance.data().reservedApiCalls : 0;
      if ((event.exists && !["processing", "retry"].includes(prior.status)) || !Number.isSafeInteger(attempts) || attempts < 0 || attempts >= maxAttempts ||
        !Number.isSafeInteger(reserved) || reserved < 0 || reserved + 4 > dailyApiLimit) {
        const reason = attempts >= maxAttempts ? "retry_limit" : "api_allowance_exhausted_or_invalid";
        tx.set(r.event, {status: "review", reason, attempts: Number.isSafeInteger(attempts) ? attempts : null, tokenHash: e.tokenID, updatedAt: timestamp()});
        review(tx, e, reason); return null;
      }
      const lease = {...e, fence: randomUUID(), attempts: attempts + 1};
      tx.set(r.event, {status: "processing", attempts: lease.attempts, tokenHash: e.tokenID, eventTimeMillis: e.eventTimeMillis, updatedAt: timestamp()});
      tx.set(r.token, {...lock, fence: lease.fence, leaseUntilMs: now() + 180_000});
      tx.set(budget, {reservedApiCalls: reserved + 4, updatedAt: timestamp()});
      return lease;
    });
  }
  async function check(tx, lease) {
    const r = refs(lease), token = await tx.get(r.token), event = await tx.get(r.event);
    if (!owned(token.data(), lease) || event.data()?.status !== "processing") throw new Error("rtdn_lease_lost");
    return r;
  }
  function complete(tx, lease, r, status, extra = {}) {
    tx.update(r.event, {status: "done", result: status, ...extra, updatedAt: timestamp()});
    tx.update(r.token, {fence: null, leaseUntilMs: 0, lastEventTimeMillis: lease.eventTimeMillis});
  }
  async function finish(lease, status) { await db.runTransaction(async tx => { const r = await check(tx, lease); complete(tx, lease, r, status); }); }
  async function fail(lease, error) {
    return db.runTransaction(async tx => {
      const r = refs(lease), lock = await tx.get(r.token);
      if (!owned(lock.data(), lease)) return "stale";
      const terminal = error instanceof PlayReviewError || lease.attempts >= maxAttempts;
      const reason = error instanceof PlayReviewError ? error.reason : "provider_or_storage_retry";
      tx.update(r.event, {status: terminal ? "review" : "retry", reason, updatedAt: timestamp()});
      tx.update(r.token, {fence: null, leaseUntilMs: 0});
      if (terminal) review(tx, lease, reason);
      return terminal ? "review" : "retry";
    });
  }
  return {claim, check, complete, finish, fail, refs};
}
module.exports = {createRtdnLedger, EVENTS, TOKENS, BUDGETS};
