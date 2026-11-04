"use strict";

const {createHash} = require("node:crypto");
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

// Fingerprint the submitted intent, not server timestamps, inventory or recalculated prices.
function canonical(value) {
  if (value === null || typeof value === "string" || typeof value === "boolean") return value;
  if (typeof value === "number" && Number.isFinite(value)) return value;
  if (Array.isArray(value)) return value.map(canonical);
  if (value && typeof value === "object" && Object.getPrototypeOf(value) === Object.prototype) {
    return Object.fromEntries(Object.keys(value).sort().map((key) => [key, canonical(value[key])]));
  }
  throw new TypeError("Unsupported direct-order intent value");
}

/** Local protocol foundation; not wired to the callable until both clients persist the same ID. */
function describeDirectRequest({uid, requestID, intent}) {
  if (typeof uid !== "string" || !uid.trim() || uid.length > 128 || uid.includes("/")) {
    throw new TypeError("Invalid owner");
  }
  if (typeof requestID !== "string" || !UUID.test(requestID)) throw new TypeError("Invalid request ID");
  const id = requestID.toLowerCase();
  const hash = (value) => createHash("sha256").update(value).digest("hex");
  return Object.freeze({
    protocolVersion: 1,
    orderID: `direct_${hash(JSON.stringify([uid, id]))}`,
    ownerUID: uid,
    requestID: id,
    fingerprint: hash(JSON.stringify(canonical(intent))),
  });
}

module.exports = {describeDirectRequest};
