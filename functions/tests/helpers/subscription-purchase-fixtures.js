"use strict";
const {randomUUID} = require("node:crypto");
const {HttpsError} = require("firebase-functions/v2/https");
const settings = {stripe: {enabled: true, connected: true}, aiSubscriptions: {enabled: true, iosAppAppleId: "123",
  creatorPriceId: "price_creator", studioPriceId: "price_studio", iosCreatorProductId: "ios.creator.month", iosStudioProductId: "ios.studio.month",
  iosCreatorYearlyProductId: "ios.creator.year", iosStudioYearlyProductId: "ios.studio.year", androidCreatorProductId: "play.creator.month",
  androidStudioProductId: "play.studio.month", androidCreatorYearlyProductId: "play.creator.year", androidStudioYearlyProductId: "play.studio.year"}};
function dependencies(db) { return {db, HttpsError, resolveRole: role => role, timestamp: () => 42,
  readLifecycle: async (tx, firestore, uid) => {
    const ref = firestore.collection("accountCommerceLifecycle").doc(uid), state = await tx.get(ref);
    if (state.exists && state.data().status !== "active") throw new HttpsError("failed-precondition", "deleting");
    return ref;
  }, recordLifecycle: (tx, ref) => tx.set(ref, {status: "active"})}; }
function intent(provider = "app_store") { return {uid: "A", requestID: randomUUID(), provider, plan: "creator", period: provider === "stripe" ? "monthly" : "yearly",
  productID: provider === "app_store" ? "ios.creator.year" : provider === "play_store" ? "play.creator.year" : "price_creator"}; }
module.exports = {settings, dependencies, intent};
