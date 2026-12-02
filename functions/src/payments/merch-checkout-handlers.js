"use strict";

const crypto = require("node:crypto");
const policy = require("./merch-checkout-request-policy");
const {createMerchCheckoutRequestClosure} = require("./merch-checkout-request-closure");
const {createHostedCheckoutSession, buildReturnPageUrl, normalizeCheckoutPlatform,
  normalizeHostedCheckoutMethod, isHostedCheckoutMethod} = require("./stripe-checkout");

function createMerchCheckoutHandlers({firestore, HttpsError, assertCallableSecurity,
  assertAccountWritesAllowed, getRuntimeConfig, loadPaymentMethodSettings, isHostedPaymentMethodEnabled,
  loadStripeSecretKey, resolveProjectId, normalizeOrderSubmissionPayload, isZeroCostOrder,
  applyZeroCostOrderState, persistOrderWithFinancialSnapshot, readOrderLifecycle, recordOrderLifecycle, recordAccountWriteLifecycle,
  now = Date.now, createCheckoutSession = createHostedCheckoutSession}) {
  const fail = (code, message) => { throw new HttpsError(code, message); };
  const requests = firestore.collection(policy.COLLECTION);
  const allowed = (config) => config.lockdown !== true && config.userWritesEnabled !== false;
  const closeRequest = createMerchCheckoutRequestClosure({firestore, HttpsError,
    readOrderLifecycle, recordAccountWriteLifecycle, now});

  async function authenticate(request, operation) {
    await assertCallableSecurity(request, operation);
    if (!request.auth?.uid) fail("unauthenticated", "Bitte anmelden.");
    await assertAccountWritesAllowed(request.auth.uid);
    return request.auth.uid;
  }

  async function complete(ref, uid) {
    const {data, orderData} = await firestore.runTransaction(async (tx) => {
      await readOrderLifecycle(tx, firestore, uid);
      const data = (await tx.get(ref)).data();
      if (!data || data.ownerUID !== uid) fail("not-found", "Checkout-Anfrage nicht gefunden.");
      const orderData = (await tx.get(firestore.collection("orders").doc(data.orderID))).data();
      if (!orderData || orderData.orderOwnerUid !== uid) fail("failed-precondition", "Bestellzuordnung benötigt Prüfung.");
      return {data, orderData};
    });
    const orderRef = firestore.collection("orders").doc(data.orderID);
    if (data.response) return data.response;
    if (orderData.stripeCheckoutSessionId || orderData.stripeCheckoutStatus !== "creating" || orderData.paymentStatus !== "pending") {
      fail("failed-precondition", "Die Zahlungsvorbereitung benötigt einen Statusabgleich durch den Support.");
    }
    const config = await getRuntimeConfig();
    if (!allowed(config)) fail("failed-precondition", "Checkout-Vorbereitung ist derzeit pausiert. Deine Anfrage bleibt erhalten.");
    if (!Number.isSafeInteger(data.startedAtMillis) || now() < data.startedAtMillis || now() - data.startedAtMillis > policy.RETRY_WINDOW_MS) {
      fail("failed-precondition", "Diese Checkout-Vorbereitung ist zu alt für eine sichere automatische Wiederholung. Bitte Support kontaktieren.");
    }
    const secretKey = loadStripeSecretKey();
    if (!secretKey || policy.hash(secretKey) !== data.providerKeyFingerprint || data.providerVersion !== policy.PROVIDER_VERSION) {
      fail("failed-precondition", "Die Zahlungsanbindung hat sich geändert. Bitte Support kontaktieren.");
    }
    // Immutable provider input + stable key; never recompute from today's catalog/prices.
    const result = await createCheckoutSession({...data.providerInput, secretKey,
      idempotencyKey: `merch-checkout-v${policy.PROVIDER_VERSION}-${ref.id}`});
    const response = {orderId: orderRef.id, checkoutUrl: result.checkoutUrl, sessionId: result.sessionId};
    return firestore.runTransaction(async (tx) => {
      const lifecycle = await readOrderLifecycle(tx, firestore, uid);
      const current = await tx.get(ref);
      const latestOrder = await tx.get(orderRef);
      if (!current.exists || current.data().ownerUID !== uid || !latestOrder.exists || latestOrder.data().orderOwnerUid !== uid) {
        fail("failed-precondition", "Checkout-Zuordnung wurde verändert.");
      }
      if (current.data().response) {
        if (current.data().response.sessionId !== result.sessionId) fail("failed-precondition", "Checkout-Session benötigt Prüfung.");
        return current.data().response;
      }
      if (latestOrder.data().stripeCheckoutSessionId && latestOrder.data().stripeCheckoutSessionId !== result.sessionId) {
        fail("failed-precondition", "Bestellung ist bereits einer anderen Zahlung zugeordnet.");
      }
      recordOrderLifecycle(tx, lifecycle, orderRef.id);
      tx.update(orderRef, {stripeCheckoutSessionId: result.sessionId, stripeCheckoutStatus: result.stripeCheckoutStatus,
        stripeCheckoutExpiresAtEpochSeconds: result.expiresAtEpochSeconds});
      tx.update(ref, {response});
      return response;
    });
  }

  async function start(request) {
    const uid = await authenticate(request, "startMerchCheckout");
    // Old store clients have no stable ID; compatibility does not imply crash-safe retries.
    const requestID = request.data?.checkoutRequestID ?? crypto.randomUUID();
    const key = policy.requestKey(uid, requestID, HttpsError);
    const ref = requests.doc(key);
    const fingerprint = policy.fingerprint(request.data || {}, HttpsError);
    const existing = await ref.get();
    if (existing.exists) {
      if (existing.data().ownerUID === uid && existing.data().state === policy.CLOSED_STATE) {
        fail("failed-precondition", "Diese Checkout-Anfrage ist endgültig geschlossen. Bitte die Auswahl neu prüfen.");
      }
      if (existing.data().ownerUID !== uid || existing.data().fingerprint !== fingerprint) {
        fail("already-exists", "Anfrage-ID wurde mit anderen Checkout-Daten verwendet.");
      }
      return complete(ref, uid);
    }
    if (!allowed(await getRuntimeConfig())) fail("failed-precondition", "Bestellungen sind derzeit pausiert.");
    const paymentMethod = normalizeHostedCheckoutMethod(request.data?.paymentMethod);
    if (!paymentMethod || !isHostedCheckoutMethod(paymentMethod)) fail("invalid-argument", "Zahlart ist nicht für Hosted Checkout vorgesehen.");
    if (!isHostedPaymentMethodEnabled(await loadPaymentMethodSettings(), paymentMethod)) {
      fail("failed-precondition", "Diese Zahlart ist aktuell nicht für den Checkout freigeschaltet.");
    }
    const secretKey = loadStripeSecretKey();
    const projectId = resolveProjectId();
    if (!secretKey || !projectId) fail("failed-precondition", "Zahlungsanbindung ist nicht vollständig konfiguriert.");
    const platform = normalizeCheckoutPlatform(request.data?.platform);
    const normalized = await normalizeOrderSubmissionPayload({...request.data, paymentMethod}, request.auth);
    const orderRef = firestore.collection("orders").doc(`checkout_${key}`);
    const free = isZeroCostOrder(normalized.orderData);
    const orderData = free ? applyZeroCostOrderState(normalized.orderData) : {
      ...normalized.orderData, paymentMethod, paymentProvider: "stripe", stripeCheckoutStatus: "creating",
    };
    const response = free ? {orderId: orderRef.id, sessionId: null,
      checkoutUrl: buildReturnPageUrl({projectId, platform, status: "success", orderId: orderRef.id})} : null;
    await persistOrderWithFinancialSnapshot(orderRef, orderData,
      {...normalized.financialSnapshot, paymentStatus: orderData.paymentStatus}, {ref, data: {
        ownerUID: uid, orderID: orderRef.id, fingerprint, startedAtMillis: now(), response,
        requestProtocolVersion: request.data?.checkoutRequestProtocolVersion === policy.REQUEST_PROTOCOL_VERSION
          ? policy.REQUEST_PROTOCOL_VERSION : 1,
        providerVersion: policy.PROVIDER_VERSION, providerKeyFingerprint: policy.hash(secretKey),
        providerInput: policy.providerInput({projectId, platform, orderId: orderRef.id, orderData, paymentMethod}),
      }});
    return complete(ref, uid);
  }

  async function recover(request) {
    const uid = await authenticate(request, "recoverMerchCheckoutRequest");
    const requestID = request.data?.checkoutRequestID;
    const ref = requests.doc(policy.requestKey(uid, requestID, HttpsError));
    if (request.data?.action === "close_without_order") {
      return closeRequest({uid, requestID, protocolVersion: request.data?.checkoutRequestProtocolVersion});
    }
    if (request.data?.action != null && request.data.action !== "recover") fail("invalid-argument", "Unbekannte Wiederaufnahmeaktion.");
    const snapshot = await ref.get();
    if (!snapshot.exists) return {found: false}; // Not found alone does NOT authorize a second order.
    const closed = policy.closureReceipt(snapshot.data(), uid, requestID, HttpsError);
    // Recheck order/financial absence in one transaction before issuing closure proof again.
    if (closed) return closeRequest({uid, requestID, protocolVersion: policy.REQUEST_PROTOCOL_VERSION});
    return {found: true, ...await complete(ref, uid)};
  }

  async function startV2(request) {
    if (request.data?.checkoutRequestProtocolVersion !== policy.REQUEST_PROTOCOL_VERSION) {
      fail("invalid-argument", "Checkout-Protokollversion fehlt.");
    }
    policy.requestKey(request.auth?.uid, request.data?.checkoutRequestID, HttpsError);
    return start(request);
  }

  return {start, startV2, recover};
}

module.exports = {createMerchCheckoutHandlers};
