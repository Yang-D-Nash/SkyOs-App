"use strict";
const {subscriptionPurchaseIssue, purchaseIssueMessage, configuredPurchaseProduct} = require("./subscription-purchase-policy");
const {readPlayAccount, recordPlayAccount} = require("./google-play-account-registry");
const COLLECTION = "aiSubscriptionPurchaseGates";
// Injected infrastructure. No store calls or payment authority in this gate.
function createSubscriptionPurchaseGate({db, HttpsError, now = Date.now, resolveRole, readLifecycle, recordLifecycle, timestamp}) {
  const ref = uid => db.collection(COLLECTION).doc(uid);
  const fail = (code, message) => { throw new HttpsError(code, message); };
  const validateID = value => typeof value === "string" && /^[a-f0-9]{8}-[a-f0-9]{4}-4[a-f0-9]{3}-[89ab][a-f0-9]{3}-[a-f0-9]{12}$/i.test(value);
  async function reserve({uid, requestID, provider, plan, period, productID}) {
    if (!uid) fail("unauthenticated", "Anmeldung erforderlich.");
    if (!validateID(requestID) || !["app_store", "play_store", "stripe"].includes(provider)) fail("invalid-argument", "Kaufvorgang ungültig.");
    return db.runTransaction(async tx => {
      const barrier = await readLifecycle(tx, db, uid);
      const user = await tx.get(db.collection("users").doc(uid));
      const entitlement = await tx.get(db.collection("users").doc(uid).collection("entitlements").doc("ai"));
      const settings = await tx.get(db.collection("appConfig").doc("paymentMethods"));
      const gate = await tx.get(ref(uid));
      const playBinding = provider === "play_store" ? await readPlayAccount(tx, db, uid) : null;
      if (!user.exists) fail("not-found", "Kontoprofil fehlt.");
      const data = user.data();
      if (!["user", "subadmin"].includes(resolveRole(data.role, data.isAdmin === true, data.email)) || data.aiAccessEnabled !== true) fail("failed-precondition", "Kontingent wird zentral verwaltet oder KI-Zugang ist pausiert.");
      const configured = configuredPurchaseProduct(settings.data(), provider, plan, period);
      if (!configured || configured !== productID) fail("failed-precondition", "Dieses Storeangebot ist nicht eindeutig freigegeben. Preise und Konfiguration neu laden.");
      const previous = gate.exists ? gate.data() : null;
      const issue = subscriptionPurchaseIssue({user: data, entitlement: entitlement.exists ? entitlement.data() : null, nowMs: now()});
      // Reopen only the SAME Stripe session, never create another charge. No stale URL after verified expiry.
      if (previous?.status === "reserved" && previous.provider === "stripe" && provider === "stripe" &&
        previous.productID === productID && previous.checkout?.checkoutUrl && (!issue || issue === "checkout_pending")) {
        return {launchAllowed: false, requestID: previous.requestID, checkout: previous.checkout};
      }
      if (issue) fail("failed-precondition", purchaseIssueMessage(issue));
      if (previous?.status === "confirmed" && (!entitlement.exists || !data.aiSubscriptionStatus)) fail("failed-precondition", purchaseIssueMessage("unknown"));
      if (previous && !["canceled", "confirmed"].includes(previous.status)) {
        fail("failed-precondition", "Ein Kaufstart ist bereits gesichert oder noch unklar. Erst Storestatus wiederherstellen bzw. Support prüfen; keine zweite Zahlung starten.");
      }
      if (previous?.requestID === requestID) fail("failed-precondition", "Vorgangs-ID wurde bereits verwendet. Storestatus zuerst prüfen.");
      const value = {requestID, provider, plan, period, productID, status: "reserved", createdAtMs: now(), updatedAt: timestamp()};
      recordLifecycle(tx, barrier); tx.set(ref(uid), value);
      if (playBinding) recordPlayAccount(tx, playBinding, timestamp);
      return {launchAllowed: true, accountID: uid, requestID, provider, plan, period, productID};
    });
  }
  async function cancel({uid, requestID}) {
    if (!uid || !validateID(requestID)) fail("invalid-argument", "Kaufvorgang fehlt.");
    return db.runTransaction(async tx => {
      const barrier = await readLifecycle(tx, db, uid);
      const gate = await tx.get(ref(uid));
      const user = await tx.get(db.collection("users").doc(uid));
      const entitlement = await tx.get(db.collection("users").doc(uid).collection("entitlements").doc("ai"));
      const value = gate.exists ? gate.data() : null;
      if (!value || value.requestID !== requestID || !["app_store", "play_store"].includes(value.provider)) fail("failed-precondition", "Kaufvorgang nicht zugeordnet.");
      if (value.status === "canceled") return {canceled: true};
      if (value.status !== "reserved") fail("failed-precondition", "Bestätigten oder unklaren Storestatus zuerst prüfen.");
      const issue = subscriptionPurchaseIssue({user: user.data() || {}, entitlement: entitlement.exists ? entitlement.data() : null, nowMs: now()});
      if (!user.exists || issue) fail("failed-precondition", purchaseIssueMessage(issue || "unknown"));
      recordLifecycle(tx, barrier); tx.update(ref(uid), {status: "canceled", updatedAt: timestamp()});
      return {canceled: true};
    });
  }
  async function attachCheckout({uid, requestID, checkout, profileUpdates = null}) {
    return db.runTransaction(async tx => {
      const barrier = await readLifecycle(tx, db, uid); const gate = await tx.get(ref(uid));
      const userRef = db.collection("users").doc(uid); const user = await tx.get(userRef);
      const value = gate.data();
      if (!user.exists || !gate.exists || value.requestID !== requestID || value.provider !== "stripe") fail("failed-precondition", "Checkout-Vorgang wurde verändert. Status prüfen.");
      if (value.status === "confirmed") return; // A verified webhook won the race; never downgrade to checkout_pending.
      if (value.status !== "reserved") fail("failed-precondition", "Checkout-Vorgang wurde verändert. Status prüfen.");
      const issue = subscriptionPurchaseIssue({user: user.data(), nowMs: now()});
      if (issue && issue !== "checkout_pending") fail("failed-precondition", purchaseIssueMessage(issue));
      recordLifecycle(tx, barrier); tx.update(ref(uid), {checkout, updatedAt: timestamp()});
      if (profileUpdates) tx.update(userRef, profileUpdates);
    });
  }
  async function confirmVerified({uid, provider, productID, status, checkoutSessionID = null, requestID = null, expires = false}) {
    if (!uid || (expires && provider !== "stripe") || (!expires && status !== "active")) return;
    await db.runTransaction(async tx => {
      const barrier = await readLifecycle(tx, db, uid); const gate = await tx.get(ref(uid));
      if (!gate.exists) return;
      const value = gate.data();
      if (value.status !== "reserved" || value.provider !== provider) return;
      if (provider === "stripe" ? !checkoutSessionID || (value.checkout?.sessionId !== checkoutSessionID && (!requestID || requestID !== value.requestID)) : value.productID !== productID) return;
      recordLifecycle(tx, barrier); tx.update(ref(uid), {status: expires ? "canceled" : "confirmed", updatedAt: timestamp()});
    });
  }
  async function cleanupDeletedAccount({uid, operationID}) {
    await db.runTransaction(async tx => {
      const lifecycle = await tx.get(db.collection("accountCommerceLifecycle").doc(uid));
      const gate = await tx.get(ref(uid));
      if (!operationID || lifecycle.data()?.status !== "deleting" || lifecycle.data()?.operationId !== operationID) fail("failed-precondition", "Kontolöschung nicht zugeordnet.");
      if (gate.exists && !["confirmed", "canceled"].includes(gate.data().status)) fail("failed-precondition", "Offenen Storevorgang zuerst prüfen.");
      const binding = await readPlayAccount(tx, db, uid);
      if (gate.exists) tx.delete(ref(uid));
      tx.delete(binding.ref);
    });
  }
  return {reserve, cancel, attachCheckout, confirmVerified, cleanupDeletedAccount};
}
module.exports = {createSubscriptionPurchaseGate, COLLECTION};
