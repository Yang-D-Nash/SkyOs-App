"use strict";

const {createHash} = require("node:crypto");
const {reserveProjectRequestAllowance} = require("./project-request-limits");
const {projectSmtpOptions} = require("./project-notification-outbox");

const {formatWebsiteInquiryMail, formatWebsiteInquiryConfirmation, normalizeBriefing} = require("./website-inquiry-mail");

const origin = "https://www.skydown.de";
const path = "/api/projektanfrage";
const maxPayloadSize = 16000;

function digest(value) {
  return createHash("sha256").update(value).digest("hex");
}

function normalize(body) {
  if (!body || typeof body !== "object" || Array.isArray(body)) return null;
  const {requestId, email, text} = body;
  if (typeof requestId !== "string" ||
      !/^[a-f0-9]{8}-[a-f0-9]{4}-4[a-f0-9]{3}-[89ab][a-f0-9]{3}-[a-f0-9]{12}$/.test(requestId) ||
      typeof email !== "string" || email.length > 254 ||
      !/^[^\s@<>(),;:"\\]+@[^\s@<>(),;:"\\]+\.[^\s@<>(),;:"\\]+$/.test(email) ||
      /[\u0000-\u001f\u007f]/.test(email) ||
      typeof text !== "string" || !text.trim() || text.length > 6000 ||
      /[\u0000-\u0008\u000b\u000c\u000e-\u001f\u007f]/.test(text)) return null;
  const briefing = normalizeBriefing(body.briefing);
  if (briefing === false) return null;
  const language = ["de", "en", "fr"].includes(body.language) ? body.language : "de";
  return {requestId, email, text: text.trim(), briefing, language};
}

function respondWithStatus(res, status, reference) {
  if (status === "accepted_by_smtp") {
    return res.status(200).json({status: "received", reference});
  }
  return res.status(202).json({status: "delivery_pending", reference});
}

async function sendCustomerConfirmation({inquiry, recipient, sender, transport, ref, logger}) {
  let confirmationStatus = "delivery_unknown";
  try {
    const result = await transport.sendMail({
      from: sender, to: {address: inquiry.email}, replyTo: {address: recipient},
      ...formatWebsiteInquiryConfirmation(inquiry),
      headers: {"Auto-Submitted": "auto-replied", "X-Auto-Response-Suppress": "All"},
      messageId: `<${ref.id}.confirmation@skydown.de>`,
    });
    if (result.accepted?.length && !result.rejected?.length) confirmationStatus = "accepted_by_smtp";
  } catch (_) {
    // An SMTP error or timeout does not prove that the confirmation was not accepted.
  }
  if (confirmationStatus === "delivery_unknown") {
    logger.error("Website inquiry confirmation delivery needs review.", {requestId: ref.id});
  }
  try {
    await ref.update({confirmationStatus, confirmationUpdatedAt: new Date()});
  } catch (_) {
    logger.error("Website inquiry confirmation state could not be updated.", {requestId: ref.id, confirmationStatus});
  }
}

function createWebsiteInquiryHandler({
  firestore, getRuntimeConfig, smtpConnection, createTransport, recipient, getSender, logger,
}) {
  return async (req, res) => {
    res.set("Cache-Control", "no-store");
    if (req.path !== path) return res.status(404).end();
    if (req.method !== "POST") return res.set("Allow", "POST").status(405).end();
    if (req.get("Origin") !== origin) return res.status(403).json({status: "forbidden"});
    if (!req.is("application/json") || !req.rawBody || req.rawBody.length > maxPayloadSize) {
      return res.status(400).json({status: "invalid"});
    }
    const inquiry = normalize(req.body);
    if (!inquiry) return res.status(400).json({status: "invalid"});
    const identity = [inquiry.email, inquiry.text];
    if (inquiry.briefing) identity.push(inquiry.briefing);
    const fingerprint = digest(JSON.stringify(identity));
    const ref = firestore.collection("websiteProjectInquiries").doc(inquiry.requestId);
    let status;
    let transport;
    let sender;
    try {
      const current = await firestore.runTransaction(async (transaction) => {
        const previous = await transaction.get(ref);
        if (previous.exists) {
          const saved = previous.data();
          return saved.fingerprint === fingerprint ? saved.status : "conflict";
        }
        const runtime = await getRuntimeConfig();
        if (runtime.lockdown === true || runtime.userWritesEnabled === false) return "paused";
        const options = projectSmtpOptions(smtpConnection());
        if (!options) return "paused";
        transport = createTransport(options);
        sender = getSender();
        await reserveProjectRequestAllowance({
          transaction, firestore, email: inquiry.email.toLowerCase(), uid: null, ip: req.ip,
          now: Date.now(),
        });
        transaction.create(ref, {
          fingerprint, email: inquiry.email, text: inquiry.text, briefing: inquiry.briefing,
          status: "sending", createdAt: new Date(),
        });
        return "new";
      });
      if (current === "conflict") return res.status(409).json({status: current});
      if (current === "paused") return res.status(503).json({status: current});
      if (current !== "new") return respondWithStatus(res, current, ref.id);
    } catch (error) {
      if (error.code === "resource-exhausted") return res.status(429).json({status: "rate_limited"});
      logger.error("Website inquiry could not be reserved.");
      return res.status(503).json({status: "unavailable"});
    }
    try {
      const result = await transport.sendMail({
        from: sender, to: recipient, replyTo: {address: inquiry.email},
        ...formatWebsiteInquiryMail(inquiry),
        messageId: `<${ref.id}@skydown.de>`,
      });
      status = result.accepted?.length && !result.rejected?.length ? "accepted_by_smtp" : "delivery_unknown";
    } catch (_) {
      status = "delivery_unknown";
    }
    if (status === "delivery_unknown") logger.error("Website inquiry delivery needs review.", {requestId: ref.id});
    try {
      if (status === "accepted_by_smtp") {
        await ref.set({fingerprint, status, deliveredAt: new Date(), confirmationStatus: "sending"});
        await sendCustomerConfirmation({inquiry, recipient, sender, transport, ref, logger});
      } else {
        await ref.update({status, updatedAt: new Date()});
      }
    } catch (_) {
      logger.error("Website inquiry delivery state could not be updated.", {requestId: ref.id, status});
    }
    return respondWithStatus(res, status, ref.id);
  };
}

module.exports = {createWebsiteInquiryHandler};
