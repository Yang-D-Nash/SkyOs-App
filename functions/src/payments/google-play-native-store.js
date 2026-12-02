"use strict";
const {createRtdnStore} = require("./google-play-rtdn-store");
const {PlayReviewError} = require("./google-play-state");
const {hash, tokenHash} = require("./google-play-contract");

// Same atomic financial projection/CAS as RTDN. The public callable retains auth, verification and ACK IO.
function createGooglePlayNativeStore(deps) {
  const store = createRtdnStore({...deps, now: deps.now || Date.now}, {check: async () => ({}), complete: () => {}});
  function materials({uid, packageName, purchaseToken, purchase, state}) {
    const binding = purchase?.externalAccountIdentifiers?.obfuscatedExternalAccountId;
    return {uid, binding, state, linked: state.linkedPurchaseToken ? tokenHash(packageName, state.linkedPurchaseToken) : null,
      lease: {source: "play_native", tokenID: tokenHash(packageName, purchaseToken), eventID: hash(JSON.stringify([
        packageName, purchaseToken, state.status, state.productId, state.currentPeriodEndEpochSeconds, state.purchaseReference]))}};
  }
  function present(error) {
    if (error instanceof PlayReviewError) throw new deps.HttpsError("failed-precondition",
      "Der Storekauf benötigt einen sicheren Abgleich. Status erneut prüfen oder Support kontaktieren; nicht erneut kaufen.", {reason: error.reason});
    throw error;
  }
  async function prepare(input) {
    const m = materials(input);
    try {
      const expected = await store.prepare(m.lease, m.binding, m.state, m.linked);
      if (expected.uid !== input.uid) throw new PlayReviewError("account_mapping_conflict");
      return {...m, expected};
    } catch (error) { return present(error); }
  }
  async function apply(prepared) {
    try {
      const result = await store.apply(prepared.lease, prepared.binding, prepared.state, prepared.linked, prepared.expected);
      return {eventId: result.eventId || `play_native_${prepared.lease.eventID}`, duplicated: result.duplicated === true};
    } catch (error) { return present(error); }
  }
  return {prepare, apply};
}
module.exports = {createGooglePlayNativeStore};
