"use strict";

const {HttpsError} = require("firebase-functions/v2/https");
const {OWNER_EMAIL} = require("./constants");

/** No claim-only admin fallback. Failures of the canonical read must propagate. */
function createCanonicalPrivilegedAccess({readUser}) {
  function fixedOwner(auth) {
    return Boolean(auth?.uid && auth.token?.email?.trim().toLowerCase() === OWNER_EMAIL && auth.token.email_verified === true);
  }
  async function role(auth) {
    if (!auth?.uid) return "user";
    // Keep a recovery path for the fixed, verified owner during role projection.
    if (fixedOwner(auth)) return "owner";
    const profile = await readUser(auth.uid);
    if (!profile || (profile.managedSettingsRevision != null && profile.managedRoleSyncStatus !== "synced") ||
        (profile.managedRoleSyncStatus != null && profile.managedRoleSyncStatus !== "synced") ||
        ["deleting", "deleted", "migrated"].includes(profile.accountStatus)) return "user";
    if (profile.role === "admin") return "admin";
    if (!profile.role && profile.isAdmin === true) return "admin";
    return "user";
  }
  async function isAdmin(auth) { return ["owner", "admin"].includes(await role(auth)); }
  async function isOwner(auth) { return fixedOwner(auth); }
  async function assertAdmin(auth) {
    if (!await isAdmin(auth)) throw new HttpsError("permission-denied", "Aktuelle Adminfreigabe erforderlich.");
  }
  async function assertOwner(auth) {
    if (!await isOwner(auth)) throw new HttpsError("permission-denied", "Verifiziertes Ownerkonto erforderlich.");
  }
  return {role, isAdmin, isOwner, isStaff: isAdmin, assertAdmin, assertOwner};
}
module.exports = {createCanonicalPrivilegedAccess};
