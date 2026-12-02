"use strict";
// Bound CPU/crypto work before certificate parsing. Never truncate a batch silently.
function boundedAppleReceiptBatch(value, errorFactory = message => new Error(message)) {
  const values = Array.isArray(value) ? value : [value];
  if (values.length > 64) throw errorFactory("Zu viele App-Store-Belege. Bitte Support zur Wiederherstellung kontaktieren.");
  let bytes = 0;
  const receipts = [];
  for (const entry of values) {
    if (typeof entry !== "string" || !entry.trim()) throw errorFactory("Ungültiger App-Store-Beleg.");
    const receipt = entry.trim(), size = Buffer.byteLength(receipt, "utf8");
    bytes += size;
    if (size > 16384 || bytes > 512000) throw errorFactory("App-Store-Belege überschreiten die sichere Anfragegröße.");
    receipts.push(receipt);
  }
  return receipts;
}
function latestAppleTransactionRevisions(entries) {
  const result = new Map();
  for (const [index, entry] of entries.entries()) {
    const key = entry.transactionId ? JSON.stringify([entry.environment, entry.transactionId]) : `unresolved-${index}`;
    const old = result.get(key);
    if (!old || entry.signedDateMs > old.signedDateMs ||
        (entry.signedDateMs === old.signedDateMs && (entry.revocationDateMs > old.revocationDateMs || entry.isUpgraded === true)))
      result.set(key, entry);
  }
  return [...result.values()];
}
module.exports = {boundedAppleReceiptBatch, latestAppleTransactionRevisions};
