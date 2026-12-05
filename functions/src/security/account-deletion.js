"use strict";

const {OWNER_EMAIL} = require("./constants");

const UID_PATTERN = /^[A-Za-z0-9_-]{1,128}$/;

/**
 * One deletion pipeline for both self-deletion and owner-initiated deletion.
 * Order guard, chat/notification/checkout cleanup, data purge and Auth removal
 * run in the same order as before; a failed step leaves checkout blocked.
 */
function createAccountDeletionRunner({
  firestore, auth, HttpsError, logger,
  beginAccountDeletion, finishAccountDeletion,
  purgeChats, purgeNotifications, cleanupCheckoutRequests, cleanupSubscription,
  purgeAccountData,
}) {
  return async function runAccountDeletion(uid, email) {
    const operation = await beginAccountDeletion(firestore, uid, email);
    if (operation.completed) return {deleted: true, alreadyDeleted: true};
    let deletionSummary;
    try {
      await purgeChats({uid, operationId: operation.operationId});
      await purgeNotifications({uid, operationId: operation.operationId});
      await cleanupCheckoutRequests({uid, operationId: operation.operationId});
      await cleanupSubscription({uid, operationID: operation.operationId});
      deletionSummary = await purgeAccountData(uid, email);
      try {
        await auth.deleteUser(uid);
      } catch (error) {
        if (error?.code !== "auth/user-not-found") throw error;
      }
    } catch (error) {
      try {
        await finishAccountDeletion(firestore, uid, operation.operationId, false);
      } catch (_) {
        logger.error("Account cleanup state could not be finalized; checkout remains blocked.", {uid});
      }
      logger.error("Account cleanup incomplete; checkout remains blocked.", {uid});
      throw new HttpsError("failed-precondition",
          "Die Kontoloeschung wurde nicht vollstaendig abgeschlossen. Bitte kontaktiere den Support.",
          {reason: "account_deletion_cleanup_incomplete"});
    }
    let lifecycleStatus = "completed";
    try {
      await finishAccountDeletion(firestore, uid, operation.operationId, true);
    } catch (_) {
      lifecycleStatus = "completion_pending";
      // Auth is already removed. Do not falsely report that account deletion failed.
      logger.error("Account removed but lifecycle completion is pending.", {uid});
    }
    logger.info("User account deleted with server cleanup.", {
      uid,
      deletedOrders: deletionSummary.deletedOrders,
      deletedStorageObjects: deletionSummary.deletedStorageObjects,
      deletedUploadSlots: deletionSummary.deletedUploadSlots,
      deletedAiUsageEvents: deletionSummary.deletedAiUsageEvents,
      deletedAiMembershipEvents: deletionSummary.deletedAiMembershipEvents,
    });
    return {deleted: true, lifecycleStatus, ...deletionSummary};
  };
}

function normalizedEmail(value) {
  return typeof value === "string" ? value.trim().toLowerCase() : "";
}

/**
 * Owner removes another account (test or abandoned sign-ups). The caller must
 * already be verified as owner. The owner account and the caller itself are
 * never deletable here; accounts with orders stay blocked by the order guard.
 */
function createOwnerAccountDeletionHandler({firestore, auth, HttpsError, logger, runAccountDeletion}) {
  return async function ownerDeleteAccount({actor, data}) {
    const uid = typeof data?.uid === "string" ? data.uid.trim() : "";
    if (!UID_PATTERN.test(uid)) {
      throw new HttpsError("invalid-argument", "Zielkonto ungueltig.", {reason: "invalid_target"});
    }
    if (uid === actor?.uid) {
      throw new HttpsError("failed-precondition", "Das eigene Konto wird hier nicht geloescht.",
          {reason: "self_target"});
    }
    let authEmail = "";
    try {
      authEmail = normalizedEmail((await auth.getUser(uid)).email);
    } catch (error) {
      if (error?.code !== "auth/user-not-found") throw error;
    }
    const profile = await firestore.doc(`users/${uid}`).get();
    const profileEmail = normalizedEmail(profile.exists ? profile.get("email") : "");
    if (authEmail === OWNER_EMAIL || profileEmail === OWNER_EMAIL) {
      throw new HttpsError("failed-precondition", "Das Owner-Konto kann nicht geloescht werden.",
          {reason: "owner_target"});
    }
    if (!authEmail && !profile.exists) {
      return {deleted: true, alreadyDeleted: true};
    }
    const result = await runAccountDeletion(uid, authEmail || profileEmail || null);
    logger.info("Owner deleted account.", {uid, actorUid: actor?.uid || null});
    return result;
  };
}

module.exports = {createAccountDeletionRunner, createOwnerAccountDeletionHandler};
