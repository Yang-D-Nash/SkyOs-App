"use strict";

const {createHash} = require("node:crypto");
const {HttpsError} = require("firebase-functions/v2/https");
const {OWNER_EMAIL, VALID_ROLES} = require("./constants");
const {projectionBlocked, activeFence, newFence, ownsFence, markProjectionFailure} = require("./role-projection-fence");

function settingsInput(data) {
  if (!data || typeof data.uid !== "string" || !/^[A-Za-z0-9_-]{1,128}$/.test(data.uid) ||
      !VALID_ROLES.includes(data.role) || !Number.isSafeInteger(data.expectedRevision) || data.expectedRevision < 0) {
    throw new HttpsError("invalid-argument", "Zielkonto, Rolle oder Revision ungueltig.");
  }
  const raw = data.settings;
  const value = {};
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) throw new HttpsError("invalid-argument", "Einstellungen fehlen.");
  const keys = ["aiAccessEnabled", "canManageMusicCatalog", "canManageVideoCatalog", "canModerateProfiles",
    "aiTextRequestsPerDay", "aiVisualRequestsPerDay", "aiAgentRequestsPerDay", "aiHistoryRetentionDays", "quotaPlan"];
  if (Object.keys(raw).some(key => !keys.includes(key))) throw new HttpsError("invalid-argument", "Unbekannte Einstellung.");
  for (const key of ["aiAccessEnabled", "canManageMusicCatalog", "canManageVideoCatalog", "canModerateProfiles"]) {
    if (typeof raw[key] !== "boolean") throw new HttpsError("invalid-argument", `${key} muss boolesch sein.`);
    value[key] = raw[key];
  }
  for (const key of ["aiTextRequestsPerDay", "aiVisualRequestsPerDay", "aiAgentRequestsPerDay"]) {
    if (!Number.isSafeInteger(raw[key]) || raw[key] < 1 || raw[key] > 100000) throw new HttpsError("invalid-argument", `${key} ausserhalb des Limits.`);
    value[key] = raw[key];
  }
  if (![1, 3, 7, 30].includes(raw.aiHistoryRetentionDays) ||
      !["free", "internal_team", "owner_unlimited", "creator", "studio"].includes(raw.quotaPlan)) {
    throw new HttpsError("invalid-argument", "Kontingent oder Aufbewahrung ungueltig.");
  }
  value.aiHistoryRetentionDays = raw.aiHistoryRetentionDays;
  value.quotaPlan = raw.quotaPlan;
  return {uid: data.uid, role: data.role, expectedRevision: data.expectedRevision, settings: value};
}

/** Firestore authority is atomic. Auth claims are a separately acknowledged projection. */
function createManagedUserSettingsHandler({db, auth, serverTimestamp, readLifecycle, recordLifecycle, now = Date.now}) {
  function paidAllowed(entitlement, plan) {
    return entitlement?.plan === plan && ["active", "trialing"].includes(entitlement.status) &&
      Number.isFinite(entitlement.periodEndEpochSeconds) && entitlement.periodEndEpochSeconds > now() / 1000;
  }
  return async ({actor, data}) => {
    if (!actor?.uid || actor.token?.email?.trim().toLowerCase() !== OWNER_EMAIL) {
      throw new HttpsError("permission-denied", "Nur das feste Owner-Konto darf Konten verwalten.");
    }
    const input = settingsInput(data);
    const account = await auth.getUser(input.uid);
    const role = account.email?.trim().toLowerCase() === OWNER_EMAIL ? "owner" : input.role;
    if (role === "owner" && account.email?.trim().toLowerCase() !== OWNER_EMAIL) throw new HttpsError("permission-denied", "Owner ist fest gebunden.");
    const settings = {...input.settings};
    if (role === "owner") {
      settings.quotaPlan = "owner_unlimited"; settings.aiAccessEnabled = true;
      settings.canManageMusicCatalog = true; settings.canManageVideoCatalog = true; settings.canModerateProfiles = true;
    } else {
      if (settings.quotaPlan === "owner_unlimited" || (role === "user" && settings.quotaPlan === "internal_team")) {
        throw new HttpsError("invalid-argument", "Kontingent passt nicht zur Rolle.");
      }
      if (role !== "admin") {
        settings.canManageMusicCatalog = false; settings.canManageVideoCatalog = false; settings.canModerateProfiles = false;
      }
    }
    const operation = createHash("sha256").update(JSON.stringify({actor: actor.uid, uid: input.uid, role, settings})).digest("hex");
    const ref = db.doc(`users/${input.uid}`);
    const fenceRef = db.doc(`managedRoleProjections/${input.uid}`);
    const attempt = newFence(operation, "managed");
    const paid = ["creator", "studio"].includes(settings.quotaPlan);
    const entitlementRef = db.doc(`users/${input.uid}/entitlements/ai`);
    const outcome = await db.runTransaction(async tx => {
      const actorBarrier = await readLifecycle(tx, db, actor.uid);
      const barrier = await readLifecycle(tx, db, input.uid);
      const snap = await tx.get(ref);
      if (!snap.exists) throw new HttpsError("not-found", "Profil fehlt. Keine automatische Neuanlage.");
      const current = snap.data();
      const fence = (await tx.get(fenceRef)).data();
      const entitlement = paid ? (await tx.get(entitlementRef)).data() : null;
      if (activeFence(fence) && !(fence.operation === operation && fence.mode === "managed" && fence.state === "confirmed")) throw projectionBlocked();
      if (current.managedRoleOperation === operation) {
        if (current.managedRoleSyncStatus === "synced" && paid && !paidAllowed(entitlement, settings.quotaPlan)) {
          throw new HttpsError("failed-precondition", "Abo inzwischen beendet. Kanonischen Serverstand neu laden.");
        }
        if (current.managedRoleSyncStatus !== "synced" && fence?.state !== "confirmed") throw projectionBlocked();
        return {revision: current.managedSettingsRevision, synced: current.managedRoleSyncStatus === "synced", fence};
      }
      if (current.managedRoleSyncStatus === "pending") throw new HttpsError("failed-precondition", "Vorherige Rollensynchronisierung muss zuerst abgeschlossen werden.");
      const revision = current.managedSettingsRevision ?? 0;
      if (!Number.isSafeInteger(revision) || revision < 0 || revision >= Number.MAX_SAFE_INTEGER) throw new HttpsError("failed-precondition", "Profilrevision ungueltig.");
      if (revision !== input.expectedRevision) throw new HttpsError("aborted", "Profil inzwischen geaendert. Neu laden.");
      if (paid && !paidAllowed(entitlement, settings.quotaPlan)) {
        throw new HttpsError("failed-precondition", "Bezahltes Kontingent braucht ein bestaetigtes Abo.");
      }
      tx.set(ref, {...settings, role, isAdmin: ["owner", "admin"].includes(role),
        managedSettingsRevision: revision + 1, managedRoleOperation: operation, managedRoleSyncStatus: "pending",
        updatedAt: serverTimestamp(), claimsUpdatedByUid: actor.uid}, {merge: true});
      tx.set(fenceRef, attempt);
      recordLifecycle(tx, barrier);
      recordLifecycle(tx, actorBarrier);
      return {revision: revision + 1, synced: false, fence: attempt};
    });
    if (!outcome.synced) {
      let entitlementChanged = false;
      let acknowledged = outcome.fence.state === "confirmed";
      try {
        if (!acknowledged) {
          await auth.setCustomUserClaims(input.uid, {...account.customClaims, role, isAdmin: ["owner", "admin"].includes(role),
            isStaff: ["owner", "admin"].includes(role), isOwner: role === "owner"});
          acknowledged = true;
        }
        entitlementChanged = await db.runTransaction(async tx => {
          const actorBarrier = await readLifecycle(tx, db, actor.uid);
          const barrier = await readLifecycle(tx, db, input.uid);
          const snapshot = await tx.get(ref);
          const current = snapshot.data();
          const fence = (await tx.get(fenceRef)).data();
          const entitlement = paid ? (await tx.get(entitlementRef)).data() : null;
          if (!ownsFence(fence, outcome.fence) || current?.managedRoleOperation !== operation || current.role !== role || current.managedSettingsRevision !== outcome.revision) {
            throw new HttpsError("aborted", "Rollenkontext geaendert.");
          }
          const expired = paid && !paidAllowed(entitlement, settings.quotaPlan);
          const downgrade = expired ? {quotaPlan: "free", aiTextRequestsPerDay: Math.min(current.aiTextRequestsPerDay, 30),
            aiVisualRequestsPerDay: Math.min(current.aiVisualRequestsPerDay, 4), aiAgentRequestsPerDay: Math.min(current.aiAgentRequestsPerDay, 18),
            aiHistoryRetentionDays: Math.min(current.aiHistoryRetentionDays, 3)} : {};
          tx.set(ref, {...downgrade, managedRoleSyncStatus: "synced", claimsSyncedAt: serverTimestamp()}, {merge: true});
          tx.set(fenceRef, {state: "complete"}, {merge: true});
          recordLifecycle(tx, barrier);
          recordLifecycle(tx, actorBarrier);
          return expired;
        });
      } catch (_) {
        try { await markProjectionFailure(db, fenceRef, outcome.fence, acknowledged); } catch (_) { /* Keep durable running fence on failed recovery. */ }
        throw new HttpsError("failed-precondition", acknowledged
            ? "Profil gespeichert und Claims bestaetigt; nur den Abschluss des identischen Auftrags erneut pruefen, keine Claims erneut senden."
            : "Profil gespeichert, Claims-Ausgang unklar. Nicht erneut senden; Ownerdiagnose erforderlich.",
            {profileCommitted: true, claimsPending: true, projectionBlocked: !acknowledged, revision: outcome.revision});
      }
      if (entitlementChanged) throw new HttpsError("failed-precondition", "Rolle synchronisiert, Abo inzwischen beendet: Kontingent sicher auf free begrenzt. Serverstand neu laden.",
          {profileCommitted: true, claimsSynced: true, entitlementChanged: true});
    }
    return {uid: input.uid, role, revision: outcome.revision, settingsApplied: true, claimsSynced: true};
  };
}
module.exports = {createManagedUserSettingsHandler, settingsInput};
