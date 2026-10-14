"use strict";

const crypto = require("crypto");
const {HttpsError} = require("firebase-functions/v2/https");

function digest(value) {
  return crypto.createHash("sha256").update(value).digest("hex");
}

// Called only for new submissions, inside the same transaction as their creation.
// No raw network address or contact email is stored in these quota documents.
async function reserveProjectRequestAllowance({transaction, firestore, email, uid, ip, now}) {
  const principal = uid ? `uid:${uid}` : ip ? `ip:${ip}` : null;
  if (!principal) {
    throw new HttpsError("failed-precondition", "Anfrage konnte nicht verifiziert werden.");
  }
  const hour = Math.floor(now / 3600000);
  const day = Math.floor(now / 86400000);
  const collection = firestore.collection("projectInquiryLimits");
  const buckets = [
    {ref: collection.doc(digest(`email:${email}:${day}`)), limit: 5, end: (day + 1) * 86400000},
    {ref: collection.doc(digest(`principal:${principal}:${hour}`)), limit: 10, end: (hour + 1) * 3600000},
  ];
  const snapshots = await Promise.all(buckets.map((bucket) => transaction.get(bucket.ref)));
  const counts = snapshots.map((snapshot) => {
    if (!snapshot.exists) return 0;
    const count = snapshot.data().count;
    if (!Number.isSafeInteger(count) || count < 0) {
      throw new HttpsError("internal", "Anfragelimit konnte nicht geprueft werden.");
    }
    return count;
  });
  if (buckets.some((bucket, index) => counts[index] >= bucket.limit)) {
    throw new HttpsError("resource-exhausted", "Zu viele Projektanfragen. Bitte spaeter erneut versuchen.");
  }
  buckets.forEach((bucket, index) => transaction.set(bucket.ref, {
    count: counts[index] + 1,
    expiresAt: new Date(bucket.end + 7 * 86400000),
  }));
}

module.exports = {reserveProjectRequestAllowance};
