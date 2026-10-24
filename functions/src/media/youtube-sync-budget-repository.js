"use strict";
const {enabled, reserveDay, reserveApproval} = require("./youtube-sync-policy");

/** Shared reservation for future owner/manual and scheduled adapters, never per consumer. */
function createYouTubeSyncBudgetRepository({firestore}) {
  const configRef = firestore.collection("youtubeCatalogSyncPrivate").doc("config");
  const budgetRef = firestore.collection("youtubeCatalogSyncPrivate").doc("dailyBudget");
  async function reserveUsing(policy, now) {
      return firestore.runTransaction(async tx => {
        const config = (await tx.get(configRef)).data() || {};
        const previous = (await tx.get(budgetRef)).data() || {};
        if (!enabled(config)) throw new Error("sync_paused");
        const next = policy(previous, now);
        tx.set(budgetRef, next);
        return next;
      });
  }
  return {
    async readConfig() { return (await configRef.get()).data() || {}; },
    reserve: now => reserveUsing(reserveDay, now),
    reserveApproval: now => reserveUsing(reserveApproval, now),
  };
}
module.exports = {createYouTubeSyncBudgetRepository};
