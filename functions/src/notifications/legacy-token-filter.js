"use strict";
const {hash} = require("./policy");
// Existing reminder delivery must respect newer device ownership/revocation too.
async function filterLegacyPushEntries({firestore, uid, entries, now = Date.now}) {
  if (!entries.length) return [];
  const refs = entries.map(entry => firestore.doc(`notificationDevices/${hash(entry.token)}`));
  const ownership = await firestore.getAll(...refs);
  return entries.filter((_, index) => {
    const row = ownership[index];
    // Pre-migration installations retain their old behavior until explicitly registered.
    return !row.exists || (row.data().uid === uid && row.data().revoked !== true && row.data().expiresAt > now());
  });
}
module.exports = {filterLegacyPushEntries};
