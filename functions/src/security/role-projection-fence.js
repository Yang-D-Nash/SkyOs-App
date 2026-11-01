"use strict";
const {randomUUID} = require("node:crypto");
const {HttpsError} = require("firebase-functions/v2/https");
function projectionBlocked() {
  return new HttpsError("failed-precondition", "Rollenabgleich laeuft oder sein Ausgang ist unklar. Nicht erneut senden; Ownerdiagnose erforderlich.", {projectionBlocked: true});
}
function activeFence(data) { return data && data.state !== "complete"; }
function newFence(operation, mode) { return {operation, mode, attempt: randomUUID(), state: "running"}; }
function ownsFence(current, expected) {
  return current?.attempt === expected.attempt && current.operation === expected.operation && current.mode === expected.mode;
}
async function markProjectionFailure(db, ref, fence, acknowledged) {
  // Never steal/expire a live or unknown provider operation. No profile/financial writes here.
  await db.runTransaction(async tx => {
    const current = (await tx.get(ref)).data();
    if (ownsFence(current, fence) && current.state !== "complete") {
      tx.set(ref, {state: acknowledged ? "confirmed" : "uncertain"}, {merge: true});
    }
  });
}
module.exports = {projectionBlocked, activeFence, newFence, ownsFence, markProjectionFailure};
