"use strict";
async function readAllocationOwner({transaction, db, uid, resolveRole, readLifecycle}) {
  if (typeof uid !== "string" || !uid || uid.length > 128 || uid.includes("/")) throw Error("apple_allocation_actor_invalid");
  const barrier = await readLifecycle(transaction, db, uid), actor = await transaction.get(db.doc(`users/${uid}`));
  if (!actor.exists || resolveRole(actor.data().role, actor.data().isAdmin === true, actor.data().email) !== "owner") throw Error("apple_allocation_owner_required");
  return barrier;
}
function validateAllocationId(value) {
  if (typeof value !== "string" || !/^[A-Za-z0-9_.:-]{1,120}$/.test(value)) throw Error("apple_allocation_request_invalid");
}
module.exports = {readAllocationOwner, validateAllocationId};
