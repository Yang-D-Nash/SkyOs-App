"use strict";

const crypto = require("crypto");
const admin = require("firebase-admin");

const COLLECTION = "projectInquiryOutbox";
const LEASE_MS = 5 * 60 * 1000;

function projectSmtpOptions(connection) {
  if (!connection) return null;
  const url = new URL(connection);
  if (!["smtp:", "smtps:"].includes(url.protocol) || !url.hostname || url.search ||
      (url.pathname && url.pathname !== "/") || url.hash) {
    throw new Error("Project notification SMTP requires a plain smtp/smtps connection URL");
  }
  const port = url.port ? Number(url.port) : url.protocol === "smtps:" ? 465 : 587;
  if (!Number.isInteger(port) || port < 1 || port > 65535) throw new Error("Invalid project SMTP port");
  return {
    host: url.hostname, port, secure: url.protocol === "smtps:" || port === 465,
    requireTLS: true,
    auth: url.username ? {user: decodeURIComponent(url.username), pass: decodeURIComponent(url.password)} : undefined,
    connectionTimeout: 10000, greetingTimeout: 10000, socketTimeout: 20000,
    tls: {rejectUnauthorized: true},
  };
}

function createProjectNotificationJob(transaction, firestore, requestId, now) {
  transaction.create(firestore.collection(COLLECTION).doc(requestId), {
    requestId, status: "queued", attempts: 0,
    dueAt: admin.firestore.Timestamp.fromMillis(now),
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}

async function finishJob(firestore, jobRef, requestRef, claimId, status) {
  await firestore.runTransaction(async (transaction) => {
    const job = await transaction.get(jobRef);
    const request = await transaction.get(requestRef);
    if (!job.exists || job.data().claimId !== claimId || job.data().status !== "sending") return;
    transaction.update(jobRef, {
      status, dueAt: admin.firestore.FieldValue.delete(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    if (request.exists) transaction.update(requestRef, {
      notificationStatus: status,
      notificationUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });
}

/** No provider side effect inside a transaction. Caller supplies a bounded single-send transport. */
async function processProjectNotificationJobs({firestore, send, configured, allowed = async () => false,
  now = Date.now(), limit = 10}) {
  if (!await allowed()) return {sent: 0, deferred: 0, review: 0, skipped: 0, failed: 0, paused: true};
  const jobs = await firestore.collection(COLLECTION)
      .where("dueAt", "<=", admin.firestore.Timestamp.fromMillis(now))
      .orderBy("dueAt").limit(limit).get();
  const summary = {sent: 0, deferred: 0, review: 0, skipped: 0, failed: 0, paused: false};
  for (const entry of jobs.docs) {
    // Re-evaluate before each claim, without consuming a transport attempt while paused.
    if (!await allowed()) { summary.paused = true; break; }
    try {
    const claimId = crypto.randomUUID();
    const requestRef = firestore.collection("appRequests").doc(entry.id);
    const claim = await firestore.runTransaction(async (transaction) => {
      const jobSnapshot = await transaction.get(entry.ref);
      const request = await transaction.get(requestRef);
      if (!jobSnapshot.exists) return null;
      const job = jobSnapshot.data();
      const due = job.dueAt?.toMillis?.();
      if (!Number.isFinite(due) || due > now) return null;
      if (!request.exists || !["project_inquiry", "production_package_inquiry"].includes(request.data().kind)) {
        transaction.update(entry.ref, {status: "request_missing", dueAt: admin.firestore.FieldValue.delete()});
        return {review: true};
      }
      if (job.status === "sending") {
        // Lease expired: SMTP may already have accepted the message. Never blindly resend.
        transaction.update(entry.ref, {status: "delivery_unknown", dueAt: admin.firestore.FieldValue.delete(),
          updatedAt: admin.firestore.FieldValue.serverTimestamp()});
        transaction.update(requestRef, {notificationStatus: "delivery_unknown",
          notificationUpdatedAt: admin.firestore.FieldValue.serverTimestamp()});
        return {review: true};
      }
      if (["sent", "delivery_unknown", "request_missing", "job_invalid"].includes(job.status)) {
        // A malformed stale dueAt must not keep terminal jobs at the front forever.
        transaction.update(entry.ref, {dueAt: admin.firestore.FieldValue.delete()});
        return null;
      }
      if (job.requestId !== entry.id || !["queued", "retry_wait", "smtp_missing"].includes(job.status)) {
        transaction.update(entry.ref, {status: "job_invalid", dueAt: admin.firestore.FieldValue.delete(),
          updatedAt: admin.firestore.FieldValue.serverTimestamp()});
        transaction.update(requestRef, {notificationStatus: "job_invalid",
          notificationUpdatedAt: admin.firestore.FieldValue.serverTimestamp()});
        return {review: true};
      }
      if (!Number.isSafeInteger(job.attempts) || job.attempts < 0 || job.attempts > 0) {
        transaction.update(entry.ref, {status: "delivery_unknown", dueAt: admin.firestore.FieldValue.delete()});
        transaction.update(requestRef, {notificationStatus: "delivery_unknown"});
        return {review: true};
      }
      if (!configured) {
        transaction.update(entry.ref, {status: "smtp_missing",
          dueAt: admin.firestore.Timestamp.fromMillis(now + 30 * 60 * 1000)});
        transaction.update(requestRef, {notificationStatus: "smtp_missing",
          notificationUpdatedAt: admin.firestore.FieldValue.serverTimestamp()});
        return {deferred: true};
      }
      transaction.update(entry.ref, {status: "sending", claimId, attempts: 1,
        dueAt: admin.firestore.Timestamp.fromMillis(now + LEASE_MS),
        updatedAt: admin.firestore.FieldValue.serverTimestamp()});
      transaction.update(requestRef, {notificationStatus: "sending",
        notificationUpdatedAt: admin.firestore.FieldValue.serverTimestamp()});
      return {data: request.data()};
    });
    if (!claim) { summary.skipped++; continue; }
    if (claim.review) { summary.review++; continue; }
    if (claim.deferred) { summary.deferred++; continue; }
    let status;
    try {
      const result = await send(entry.id, claim.data);
      status = result === true ? "sent" : "delivery_unknown";
    } catch (_) {
      // An SMTP timeout/error is not reliable evidence that nothing was delivered.
      status = "delivery_unknown";
    }
    await finishJob(firestore, entry.ref, requestRef, claimId, status);
    if (status === "sent") summary.sent++;
    else summary.review++;
    } catch (_) {
      // Leave uncommitted or leased state for the next sweep; continue independent jobs.
      // In particular, never turn a failed post-SMTP database commit into a resend.
      summary.failed++;
    }
  }
  return summary;
}

module.exports = {createProjectNotificationJob, processProjectNotificationJobs, projectSmtpOptions};
