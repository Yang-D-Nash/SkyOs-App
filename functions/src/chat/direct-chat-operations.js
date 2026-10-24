"use strict";
const {randomUUID} = require("node:crypto");
const {sanitizeChatCostPolicy} = require("./direct-chat-cost-policy");

/** Owner-only operational counts; no messages, profiles or arbitrary document paths. */
function createChatOperationsHandler({firestore, HttpsError, assertOwner,
  readAccountWriteLifecycle, recordAccountWriteLifecycle, invalidateRuntimeConfigCache, now = Date.now}) {
  return async request => {
    await assertOwner(request.auth);
    if (request.auth?.token?.role !== "owner") throw new HttpsError("permission-denied", "Bestätigte Ownerrolle erforderlich.");
    if (!request.app) throw new HttpsError("failed-precondition", "App-Verifizierung fehlt.");
    const input = request.data || {};
    if (!["status", "saveLimits", "pause"].includes(input.action)) throw new HttpsError("invalid-argument", "Unbekannte Betriebsaktion.");
    const runtimeRef = firestore.collection("system").doc("runtimeConfig");
    const capacityRef = firestore.collection("directChatOperations").doc("dailyCapacity");
    const result = await firestore.runTransaction(async tx => {
      const barrier = await readAccountWriteLifecycle(tx, firestore, request.auth.uid);
      const runtime = await tx.get(runtimeRef);
      const capacity = await tx.get(capacityRef);
      const raw = runtime.data() || {};
      const revision = raw.directChatOperationsRevision ?? 0;
      if (!Number.isSafeInteger(revision) || revision < 0) throw new HttpsError("failed-precondition", "Betriebsrevision muss geprüft werden.");
      const previousPolicy = sanitizeChatCostPolicy(raw.directChatCostPolicy);
      let effectivePolicy = previousPolicy;
      let enabled = raw.directChatEnabled === true;
      if (input.action !== "status") {
        if (input.revision !== revision) throw new HttpsError("aborted", "Chatsteuerung wurde geändert. Bitte neu laden.");
        const note = typeof input.note === "string" ? input.note.trim() : "";
        if (!note || note.length > 300) throw new HttpsError("invalid-argument", "Bitte eine Begründung mit 1–300 Zeichen eingeben.");
        const updates = {directChatOperationsRevision: revision + 1};
        if (input.action === "saveLimits") {
          effectivePolicy = sanitizeChatCostPolicy(input.policy);
          if (Object.values(effectivePolicy).some(value => value === null) ||
              effectivePolicy.dailySendAttempts > effectivePolicy.dailyActions ||
              effectivePolicy.perUserDailySendAttempts > effectivePolicy.perUserDailyActions ||
              effectivePolicy.perUserDailyActions > effectivePolicy.dailyActions ||
              effectivePolicy.perUserDailySendAttempts > effectivePolicy.dailySendAttempts) {
            throw new HttpsError("invalid-argument", "Grenzen sind unvollständig oder widersprüchlich.");
          }
          updates.directChatCostPolicy = effectivePolicy;
        } else { updates.directChatEnabled = false; enabled = false; }
        recordAccountWriteLifecycle(tx, barrier);
        tx.set(runtimeRef, updates, {merge: true});
        tx.set(firestore.collection("directChatOperationAudit").doc(randomUUID()), {
          actor: request.auth.uid, action: input.action, note, at: now(), revision: revision + 1,
          previousPolicy, policy: effectivePolicy, previouslyEnabled: raw.directChatEnabled === true, enabled,
        });
      }
      const today = Math.floor(now() / 86400000);
      const ledger = capacity.data() || {};
      const validCount = value => Number.isSafeInteger(value) && value >= 0;
      const invalidDay = capacity.exists && !validCount(ledger.day);
      const freshDay = !capacity.exists || (!invalidDay && ledger.day !== today);
      const actions = invalidDay ? null : (freshDay ? 0 : (validCount(ledger.actions) ? ledger.actions : null));
      const sends = invalidDay ? null : (freshDay ? 0 : (validCount(ledger.sendAttempts) ? ledger.sendAttempts : null));
      return {revision: revision + (input.action === "status" ? 0 : 1), policy: effectivePolicy,
        enabled, moderationReady: raw.directChatModerationReady === true,
        deletionReady: raw.directChatDeletionReady === true,
        lockdown: raw.lockdown === true || raw.userWritesEnabled === false,
        day: new Date(today * 86400000).toISOString().slice(0, 10), actions, sendAttempts: sends,
        observedAt: now(), euroCost: null};
    });
    if (input.action !== "status") invalidateRuntimeConfigCache();
    return result;
  };
}

module.exports = {createChatOperationsHandler};
