"use strict";

const {randomUUID} = require("node:crypto");
const {customerOrderConfirmation} = require("./customer-order-confirmation");

const COLLECTION = "orderCustomerNotifications";
const KINDS = ["confirmation", "invoice"];
const LEASE_MS = 10 * 60 * 1000;
const TERMINAL = ["accepted_by_smtp", "delivery_unknown", "payment_review_required", "legacy_review_required"];
const RETRYABLE = ["queued", "smtp_missing", "preparation_retry", "invoice_review_required", "data_review_required"];

function paymentAllowed(order) {
  return order?.paymentStatus === "confirmed" && order.fulfillmentProvider === "manual" &&
    order.refunded !== true && !order.refundStatus && order.cancelled !== true &&
    !/refund|cancel|disput|chargeback/i.test(`${order.status || ""} ${order.stripeCheckoutStatus || ""}`);
}

function createCustomerOrderOutbox({firestore, timestamp, time, send, smtpConfigured, invoices,
  supportEmail, allowed = async () => false, now = Date.now}) {
  const refFor = (orderId, kind) => firestore.collection(COLLECTION).doc(`${orderId}_${kind}`);
  async function enqueue(event) {
    const after = event.data?.after?.data();
    if (!paymentAllowed(after) || event.data?.before?.data()?.paymentStatus === "confirmed") return;
    const orderId = event.params.orderId;
    if (!/^[A-Za-z0-9_-]{1,120}$/.test(orderId)) return;
    await firestore.runTransaction(async (tx) => {
      // Previous implementation used the bare order ID. Never replay that ambiguous legacy send.
      const legacy = await tx.get(firestore.collection(COLLECTION).doc(orderId));
      const refs = KINDS.map((kind) => refFor(orderId, kind));
      const snapshots = await Promise.all(refs.map((ref) => tx.get(ref)));
      for (let i = 0; i < KINDS.length; i++) {
        if (snapshots[i].exists) continue;
        tx.create(refs[i], {orderId, kind: KINDS[i], status: legacy.exists ? "legacy_review_required" : "queued",
          ...(legacy.exists ? {} : {dueAt: time(now())}), checks: 0, transportAttempts: 0,
          createdAt: timestamp(), updatedAt: timestamp()});
      }
    });
    for (const kind of KINDS) await process(refFor(orderId, kind));
  }
  async function finish(ref, token, patch) {
    await firestore.runTransaction(async (tx) => {
      const current = (await tx.get(ref)).data();
      if (current?.claimToken !== token) return;
      tx.update(ref, {...patch, claimToken: null, updatedAt: timestamp()});
    });
  }
  async function process(ref) {
    if (!await allowed()) return;
    const token = randomUUID();
    const claim = await firestore.runTransaction(async (tx) => {
      const job = (await tx.get(ref)).data();
      if (!job || !KINDS.includes(job.kind) || ref.id !== `${job.orderId}_${job.kind}` ||
          !Number.isFinite(job.dueAt?.toMillis?.()) || job.dueAt.toMillis() > now() || TERMINAL.includes(job.status)) return null;
      if (job.status === "sending") {
        tx.update(ref, {status: "delivery_unknown", dueAt: null, updatedAt: timestamp()});
        return null;
      }
      if (![...RETRYABLE, "preparing"].includes(job.status)) return null;
      const order = (await tx.get(firestore.collection("orders").doc(job.orderId))).data();
      if (!paymentAllowed(order)) {
        tx.update(ref, {status: "payment_review_required", dueAt: null, updatedAt: timestamp()});
        return null;
      }
      const checks = (job.checks || 0) + 1;
      tx.update(ref, {status: "preparing", claimToken: token, checks,
        dueAt: time(now() + LEASE_MS), updatedAt: timestamp()});
      return {job: {...job, checks}, order};
    });
    if (!claim) return;
    const defer = async (status, code) => finish(ref, token, {status, errorCode: code,
      dueAt: claim.job.checks < 7 ? time(now() + 24 * 60 * 60 * 1000) : null});
    let mail;
    try {
      if (!await smtpConfigured()) return await defer("smtp_missing", "smtp_missing");
      mail = customerOrderConfirmation(claim.job.orderId, claim.order, supportEmail);
      if (claim.job.kind === "invoice") {
        const prepared = await invoices.prepare(claim.job.orderId);
        mail = {...mail, subject: `Skydown - Rechnung ${prepared.invoice.number}`,
          text: `Hallo,\n\nanbei deine Rechnung ${prepared.invoice.number} zur Bestellung ${claim.job.orderId}.\nDer Betrag ist bereits bezahlt. Bitte nicht erneut überweisen.\n\nBei Fragen: ${supportEmail}`,
          attachments: [prepared.attachment]};
      }
    } catch (error) {
      const safeCodes = ["invoice_configuration_incomplete", "invoice_scope_unsupported", "payment_time_missing",
        "invoice_email_consent_missing", "invoice_recipient_incomplete", "invoice_tax_mismatch", "invoice_counter_invalid",
        "invoice_archive_invalid", "invoice_archive_changed", "invoice_pdf_too_large"];
      const code = safeCodes.includes(error.message) ? error.message : "preparation_failed";
      return defer(claim.job.kind === "invoice" ? "invoice_review_required" : "data_review_required", code);
    }
    // Check the lease, runtime and latest payment immediately before the irreversible transport call.
    if (!await allowed()) return finish(ref, token, {status: "queued", dueAt: time(now() + 60 * 60 * 1000)});
    const sending = await firestore.runTransaction(async (tx) => {
      const job = (await tx.get(ref)).data();
      const order = (await tx.get(firestore.collection("orders").doc(claim.job.orderId))).data();
      if (job?.claimToken !== token || job.status !== "preparing" || job.dueAt.toMillis() <= now()) return false;
      if (!paymentAllowed(order)) {
        tx.update(ref, {status: "payment_review_required", claimToken: null, dueAt: null, updatedAt: timestamp()});
        return false;
      }
      tx.update(ref, {status: "sending", transportAttempts: (job.transportAttempts || 0) + 1,
        dueAt: time(now() + LEASE_MS), updatedAt: timestamp()});
      return true;
    });
    if (!sending) return;
    let status = "delivery_unknown";
    try { if (await send({...mail, messageId: `<${ref.id}@orders.skydown.app>`})) status = "accepted_by_smtp"; }
    catch (_) { /* SMTP errors/timeouts do not prove non-delivery. Operator review, no automatic resend. */ }
    await finish(ref, token, {status, dueAt: null, errorCode: status === "delivery_unknown" ? "smtp_delivery_uncertain" : null});
  }
  async function sweep() {
    if (!await allowed()) return;
    const jobs = await firestore.collection(COLLECTION).where("dueAt", "<=", time(now())).orderBy("dueAt").limit(10).get();
    for (const job of jobs.docs) {
      try { await process(job.ref); }
      catch (_) { /* Leave lease/queued state for bounded recovery, continue unrelated customers. */ }
    }
  }
  async function retry({orderId, kind}) {
    if (!/^[A-Za-z0-9_-]{1,120}$/.test(orderId || "") || !KINDS.includes(kind)) throw new Error("invalid_job");
    await firestore.runTransaction(async (tx) => {
      const ref = refFor(orderId, kind);
      const job = (await tx.get(ref)).data();
      if (!job || !RETRYABLE.includes(job.status) || job.transportAttempts !== 0) throw new Error("unsafe_retry");
      tx.update(ref, {status: "queued", checks: 0, dueAt: time(now()), updatedAt: timestamp()});
    });
    return {queued: true};
  }
  return {enqueue, sweep, retry};
}

module.exports = {createCustomerOrderOutbox};
