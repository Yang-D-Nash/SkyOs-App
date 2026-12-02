"use strict";
const {accountHash} = require("./google-play-contract");
const COLLECTION = "playSubscriptionAccounts";
async function readPlayAccount(tx, db, uid) {
  if (typeof uid !== "string" || !uid || uid.length > 128 || uid.includes("/")) throw new Error("play_account_uid_invalid");
  const id = accountHash(uid), ref = db.collection(COLLECTION).doc(id), snapshot = await tx.get(ref);
  if (snapshot.exists && snapshot.data().uid !== uid) throw new Error("play_account_mapping_conflict");
  return {id, ref, uid};
}
function recordPlayAccount(tx, binding, timestamp) {
  tx.set(binding.ref, {uid: binding.uid, schemaVersion: 1, updatedAt: timestamp()});
}
function createPlayAccountRegistry({db, readLifecycle, recordLifecycle, timestamp}) {
  // Only call after verified Google account binding, never with a client-supplied hash.
  return async uid => db.runTransaction(async tx => {
    const barrier = await readLifecycle(tx, db, uid);
    const user = await tx.get(db.collection("users").doc(uid));
    const binding = await readPlayAccount(tx, db, uid);
    if (!user.exists) throw new Error("play_account_missing");
    recordLifecycle(tx, barrier); recordPlayAccount(tx, binding, timestamp);
  });
}
module.exports = {COLLECTION, readPlayAccount, recordPlayAccount, createPlayAccountRegistry};
