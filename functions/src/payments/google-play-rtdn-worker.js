"use strict";
const {readRtdn} = require("./google-play-rtdn-policy");
const {resolveGooglePlaySubscriptionState, PlayReviewError} = require("./google-play-state");
const {nativeSubscriptionProductMap} = require("./native-subscription-catalog");
const {tokenHash} = require("./google-play-contract");
const {createRtdnLedger} = require("./google-play-rtdn-ledger");
const {createRtdnStore} = require("./google-play-rtdn-store");
function createGooglePlayRtdnWorker(deps, config) {
  const ledger = createRtdnLedger({...deps, dailyApiLimit: config.dailyApiLimit, maxAttempts: 3});
  const store = createRtdnStore(deps, ledger);
  return async event => {
    let input;
    try { input = readRtdn(event, config); }
    catch (error) {
      if (error instanceof PlayReviewError) { deps.onRejected?.(error.reason); return {status: "rejected", reason: error.reason}; }
      throw error;
    }
    if (input.ignored) return {status: "ignored", reason: input.reason};
    const lease = await ledger.claim(input);
    if (!lease) return {status: "duplicate_or_review"};
    try {
      const settings = await deps.db.collection("appConfig").doc("paymentMethods").get();
      const mapping = nativeSubscriptionProductMap(settings.data(), "android");
      if (!Object.values(mapping).includes("creator") || !Object.values(mapping).includes("studio")) throw new PlayReviewError("product_configuration_missing");
      let purchase = await deps.fetchPurchase({packageName: input.packageName, purchaseToken: input.token});
      const binding = purchase?.externalAccountIdentifiers?.obfuscatedExternalAccountId;
      if (typeof binding !== "string" || !/^[0-9a-f]{64}$/.test(binding)) throw new PlayReviewError("account_binding_missing");
      let state = resolveGooglePlaySubscriptionState({purchase, productIdToPlan: mapping, nowEpochSeconds: Math.floor(deps.now() / 1000)});
      lease.verifiedOrder = state.purchaseReference;
      if (state.status === "pending") { await ledger.finish(lease, "pending"); return {status: "pending"}; }
      const linked = state.linkedPurchaseToken ? tokenHash(input.packageName, state.linkedPurchaseToken) : null;
      const expected = await store.prepare(lease, binding, state, linked);
      lease.verifiedUID = expected.uid;
      if (state.needsAcknowledgement) {
        let ackError;
        try { await deps.acknowledge({packageName: input.packageName, subscriptionId: state.productId, purchaseToken: input.token}); }
        catch (error) { ackError = error; }
        // Ambiguous ACK responses are checked against Google, never inferred from a timeout.
        purchase = await deps.fetchPurchase({packageName: input.packageName, purchaseToken: input.token});
        if (purchase?.externalAccountIdentifiers?.obfuscatedExternalAccountId !== binding) throw new PlayReviewError("account_binding_changed");
        state = resolveGooglePlaySubscriptionState({purchase, requestedProductId: state.productId, productIdToPlan: mapping, nowEpochSeconds: Math.floor(deps.now() / 1000)});
        const freshLinked = state.linkedPurchaseToken ? tokenHash(input.packageName, state.linkedPurchaseToken) : null;
        if (freshLinked !== linked) throw new PlayReviewError("purchase_link_changed");
        if (state.acknowledgementState !== "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED") throw ackError || new Error("acknowledgement_unconfirmed");
      }
      return await store.apply(lease, binding, state, linked, expected);
    } catch (error) {
      if ([401, 403].includes(error.status)) error = new PlayReviewError("play_api_access_unavailable");
      const result = await ledger.fail(lease, error);
      if (result === "retry" || result === "stale") throw new Error(`Play RTDN ${result}; event ${input.eventID}`);
      return {status: "review_required"};
    }
  };
}
module.exports = {createGooglePlayRtdnWorker};
