"use strict";
const {normalizePaidPeriod} = require("../security/paid-ai-period");
const {assertGoogleSubscriptionAccount} = require("./native-subscription-account");
const {tokenHash, PACKAGE} = require("./google-play-contract");
const {nativeSubscriptionProductMap} = require("./native-subscription-catalog");
const {resolveGooglePlaySubscriptionState} = require("./google-play-state");
const {normalizeGoogleNetProceeds} = require("./google-net-proceeds");
const {createNetImportLedger, netImportReason} = require("./store-net-import-ledger");
function createGoogleNetImporter({enabled = false, db, fetchPurchase, fetchOrder, recordFunding, freezeFunding,
  readLifecycle, dailyApiLimit, now = Date.now}) {
  if (enabled !== true) return async () => ({status: "disabled", credited: false});
  const ledger = createNetImportLedger({db, dailyApiLimit, now});
  return async ({uid, purchaseToken, requestId}) => {
    if (typeof uid !== "string" || !uid || uid.length > 128 || uid.includes("/") ||
        typeof purchaseToken !== "string" || !purchaseToken || purchaseToken.length > 4096 || /[\s\x00-\x1f]/.test(purchaseToken)) throw Error("net_import_account_or_token_invalid");
    const tokenID = tokenHash(PACKAGE, purchaseToken);
    const snapshot = await db.runTransaction(async tx => {
      await readLifecycle(tx, db, uid);
      const [user, canonical, settings] = await tx.getAll(db.doc(`users/${uid}`), db.doc(`users/${uid}/entitlements/ai`), db.doc("appConfig/paymentMethods"));
      const period = normalizePaidPeriod(canonical.data()?.paidAiPeriod);
      if (!user.exists || !period || period.provider !== "play_store" || canonical.data().playPurchaseTokenHash !== tokenID ||
          canonical.data().provider !== "play_store" || canonical.data().productId !== period.productId || canonical.data().purchaseReference !== period.purchaseReference)
        throw Error("net_import_canonical_binding_missing");
      return {period, mapping: nativeSubscriptionProductMap(settings.data(), "android")};
    });
    const attempt = await ledger.claim({requestId, provider: "play_store", targetKey: `${uid}:${tokenID}:${snapshot.period.purchaseReference}`, apiCalls: 2});
    if (!attempt) return {status: "already_admitted", credited: false};
    try {
      const purchase = await fetchPurchase({packageName: PACKAGE, purchaseToken});
      assertGoogleSubscriptionAccount({uid, purchase});
      const state = resolveGooglePlaySubscriptionState({purchase, requestedProductId: snapshot.period.productId,
        productIdToPlan: snapshot.mapping, nowEpochSeconds: Math.floor(now() / 1000)});
      const order = await fetchOrder({packageName: PACKAGE, orderId: snapshot.period.purchaseReference});
      const normalized = normalizeGoogleNetProceeds({order, state, period: snapshot.period, tokenID, now: now()});
      const result = normalized.action === "freeze" ? await freezeFunding({uid, ...normalized}) :
        await recordFunding({uid, proof: normalized.proof, expectedPeriod: normalized.period});
      await ledger.finish(attempt, "completed");
      return {...result, evidenceLevel: "provider_net_not_bank_payout"};
    } catch (error) {
      const reason = netImportReason(error);
      await ledger.finish(attempt, "review_required", reason);
      return {status: "review_required", reason, credited: false};
    }
  };
}
module.exports = {createGoogleNetImporter};
